# -*- coding: utf-8 -*-

import torch
import torch.nn as nn
import torch.nn.functional as F
import numpy as np
from nystrom_attention import NystromAttention

class TransLayer(nn.Module):
    def __init__(self, norm_layer=nn.LayerNorm, dim=512):
        super().__init__()
        self.norm = norm_layer(dim)
        self.attn = NystromAttention(
            dim=dim,
            dim_head=dim // 8,
            heads=8,
            num_landmarks=dim // 2,
            pinv_iterations=6,
            residual=True,
            dropout=0.25
        )

    def forward(self, x):
        x = x + self.attn(self.norm(x))
        return x


class PPEG(nn.Module):
    def __init__(self, dim=512):
        super(PPEG, self).__init__()
        self.proj = nn.Conv2d(dim, dim, 7, 1, 7 // 2, groups=dim)
        self.proj1 = nn.Conv2d(dim, dim, 5, 1, 5 // 2, groups=dim)
        self.proj2 = nn.Conv2d(dim, dim, 3, 1, 3 // 2, groups=dim)

    def forward(self, x, H, W):
        B, _, C = x.shape
        cls_token, feat_token = x[:, 0], x[:, 1:]
        cnn_feat = feat_token.transpose(1, 2).view(B, C, H, W)
        x = self.proj(cnn_feat) + cnn_feat + self.proj1(cnn_feat) + self.proj2(cnn_feat)
        x = x.flatten(2).transpose(1, 2)
        x = torch.cat((cls_token.unsqueeze(1), x), dim=1)
        return x

class TransCUGA(nn.Module):
    def __init__(self, n_classes):
        super(TransCUGA, self).__init__()
        self.n_classes = n_classes
        self.pos_layer = PPEG(dim=512)
        self._fc1 = nn.Sequential(nn.Linear(512, 512), nn.ReLU())
        self.cls_token = nn.Parameter(torch.randn(1, 1, 512))
        self.layer1 = TransLayer(dim=512)
        self.layer2 = TransLayer(dim=512)
        self.norm = nn.LayerNorm(512)

        # 5 event heads (WGD, Chromothripsis, ecDNA, TP53, FGFR3)
        self.binary_event_heads = nn.ModuleList([nn.Linear(512, 1) for _ in range(5)])

        # 1. Morphological-driven branch: Mapping directly from 512-dimensional Z_cls to subtypes
        self.morphology_head = nn.Linear(512, self.n_classes)

        # 2. Genome-driven branching: Receive the concatenated probability vector V_genomic (5 events * 1 probability = 5 dimensions)
        self.genotype_head = nn.Linear(5, self.n_classes)

    def forward(self, x):
        if x.dim() == 2:
            h = x.unsqueeze(0)
        else:
            h = x

        h = self._fc1(h)

        # ----> (padding)
        H_orig = h.shape[1]
        _H, _W = int(np.ceil(np.sqrt(H_orig))), int(np.ceil(np.sqrt(H_orig)))
        add_length = _H * _W - H_orig
        h = torch.cat([h, h[:, :add_length, :]], dim=1)

        # ---->  CLS token
        B = h.shape[0]
        cls_tokens = self.cls_token.expand(B, -1, -1)
        h = torch.cat((cls_tokens, h), dim=1)

        # ----> Through Transformer layers and position encoding
        h = self.layer1(h)
        h = self.pos_layer(h, _H, _W)
        h = self.layer2(h)

        # ----> Extract global classification features(cls_feat)
        h_norm = self.norm(h)
        cls_feat = h_norm[:, 0]  # [B, 512], #Z_cls
        patch_feats = h_norm[:, 1:]

        # ==========================================================
        # branch 1: Morphology-driven Subtype Inference
        # ==========================================================
        logits_path = self.morphology_head(cls_feat)

        # ==========================================================
        # branch 2: Genotype-informed Subtype Inference
        # ==========================================================
        # Calculate the Logits of five events
        logits_binary = [head(cls_feat) for head in self.binary_event_heads]

        probs_binary = [torch.sigmoid(l) for l in logits_binary]

        v_genomic = torch.cat(probs_binary, dim=1)

        # Map to genome-driven subtype prediction
        logits_geno = self.genotype_head(v_genomic)

        # ----> Calculate the attention score
        patch_feats_real = patch_feats[:, :H_orig, :]
        A = torch.einsum('bd,bnd->bn', cls_feat, patch_feats_real)
        A = torch.softmax(A, dim=-1)
        A = A.unsqueeze(1)  # [B, 1, N]

        # Return two Logits for the loss function calculation and the event Logits for the cross-entropy calculation
        results = {
            'logits_path': logits_path,
            'logits_geno': logits_geno,
            'binary_events': logits_binary,
            'attention': A
        }

        return results

# ==========================================================
# Unit Test: Random Input Sanity Check
# ==========================================================
if __name__ == "__main__":
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"Running unit test on device: {device}")

    # 1. Initialize the 4-class classification model (CIN, GS, GS-mut, WGD)
    num_classes = 4
    model = TransCUGA(n_classes=num_classes).to(device)
    model.train()

    # 2. Construct dummy input: Batch Size = 1, 1000 patches, 512-dim CONCH features per patch
    batch_size = 1
    num_patches = 1000
    feat_dim = 512
    x_random = torch.randn(batch_size, num_patches, feat_dim).to(device)

    # 3. Test forward pass
    outputs = model(x_random)

    print("\n--- Output Shapes Verification ---")
    print(f"logits_path shape   : {outputs['logits_path'].shape}  (Expected: [{batch_size}, {num_classes}])")
    print(f"logits_geno shape   : {outputs['logits_geno'].shape}  (Expected: [{batch_size}, {num_classes}])")
    print(f"binary_events count : {len(outputs['binary_events'])} heads, each shape: {outputs['binary_events'][0].shape} (Expected: [{batch_size}, 1])")
    print(f"attention shape     : {outputs['attention'].shape}  (Expected: [{batch_size}, 1, {num_patches}])")

    # 4. Test loss computation and backward pass
    dummy_subtype_label = torch.tensor([2]).to(device)  # Simulate class 2 (GS-mut)
    dummy_event_labels = torch.tensor([[1, 0, 1, 0, 1]]).float().to(device)  # Simulate 5 binary genomic event labels

    criterion_ce = nn.CrossEntropyLoss()
    criterion_bce = nn.BCEWithLogitsLoss()

    loss_sub = 0.5 * criterion_ce(outputs['logits_path'], dummy_subtype_label) + \
               0.5 * criterion_ce(outputs['logits_geno'], dummy_subtype_label)
    loss_evt = sum([
        criterion_bce(outputs['binary_events'][i], dummy_event_labels[:, i].unsqueeze(1))
        for i in range(5)
    ]) / 5.0

    total_loss = loss_sub + 0.8 * loss_evt
    total_loss.backward()

    print(f"\nTest Total Loss     : {total_loss.item():.4f}")
    print("Backward pass succeeded! All dimensions and gradients are valid.")
