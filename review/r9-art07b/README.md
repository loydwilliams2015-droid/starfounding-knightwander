# Starfounding Knightwander — R9 ART07B return-evidence kit

A small companion to the byte-identical ART07 review suite. No player sprite, game source, gameplay state, or production branch changed.

## Collect on your workstation
1. Download and extract SK_R9_ART07_review_suite.zip from the r9-art07-review branch; it contains both lab ZIPs and original review.py. Extract this companion ZIP next to it.
2. Use the qualified standard Godot 4.7.2 Linux executable (ed1daf0bf) and Python 3.10+ with Pillow, NumPy and DejaVu fonts for the original lab tests. On a graphical Pop!_OS desktop, from the directory containing both extracted folders:

       python3 SK_R9_ART07B_evidence_kit/evidence.py collect --suite SK_R9_ART07_review_suite --godot /path/to/Godot_v4.7.2-stable_linux.x86_64 --output sk-art07-return

   Replace the Godot location with the actual executable path; use godot if the qualified version is on PATH. The output directory must not already exist. By default this runs native checks, 13 graphical captures, and 9 comparative frame-interval summary measurements at the original fixture's 1280x720 requested window size. If you want only the graphical captures, append --graphics-only. To verify setup without a display, append --native-only.
3. Return sk-art07-return/SK_R9_ART07B_return_evidence.zip to the project discussion. Even if the runner reports a blocked or failed gate, it creates a small return ZIP containing available evidence, not fabricated screenshots. This does not upload anything automatically.

## Human review
Open the original ART07_REVIEW.csv. For fixture gates, use OPEN, PASS, REVISE or REJECT, adding notes for each decision. Keep the private-incumbent gates blocked and SK-D01.01 deferred. Once edited, you may repack the same existing run with the reviewed CSV:

    python3 SK_R9_ART07B_evidence_kit/evidence.py pack sk-art07-return/run sk-art07-return/SK_R9_ART07B_with_review.zip --review-csv SK_R9_ART07_review_suite/ART07_REVIEW.csv

No rewrite of original suite ZIPs is needed. Do not publicly publish returned evidence without checking its contents; logs can contain local file paths, device names and your review notes.

## Independently verify a return ZIP
Keep the original lab ZIPs available so the verifier can load their pinned pixel-check scripts.

    python3 SK_R9_ART07B_evidence_kit/evidence.py verify sk-art07-return/SK_R9_ART07B_return_evidence.zip --suite SK_R9_ART07_review_suite --report sk-art07-return/verification.json

The verifier checks strict ZIP membership and size limits, SHA-256 per file, original archive ID, six test logs, import/smoke status and actual PNG dimensions. When complete graphical captures exist, it runs the original pixel checks from the independently pinned lab ZIPs, never returned executable code. It validates all nine reported timing summaries, recalculates medians, rejects inconsistent renderers/viewports, and distinguishes reviewer declarations from automatic checks. The --require-complete option makes missing graphics/profile evidence exit nonzero. The default verifier may succeed on a consistent partial return with OPEN gates; read the report states.

The measured frame intervals are **summary records**, not raw 300-sample traces, hardware attestation, GPU-only timing, or integrated game certification. The 120 Hz reference (8.33 ms total frame budget) is a comparison only. The current original experiment requests 1280x720, not your actual 1920x1080 full-game acceptance resolution. Human approval, actual GPU profile at gameplay resolution, and game integration still require separate evidence. Screenshots and returned logs cannot establish the submitting device's authenticity by hashes alone.

## Verified in the development environment

- Fresh ART07 native test run: 436/436 assertions across both labs. Qualification of graphical capture remained blocked (no DISPLAY/WAYLAND_DISPLAY). The collector returned an evidence ZIP anyway.
- Independent verification of that returned bundle: integrity PASS, 436/436 native assertions consistent with actual logs; graphical and performance gates OPEN. Both previous archives preserved.
- 37 positive and fault-injection verifier tests passed. Synthetic timing records are test data only, not performance evidence. The genuine blocked_gate_report.json documents the actual blocked run. The collector log has been summarized to remove temporary workspace paths.
- Public review candidate only. No private STAR07A source, no production integration, no alteration of existing archive identities. SK-D01.01 deferred.

Run the verifier tests locally with Python and Pillow:

    python3 SK_R9_ART07B_evidence_kit/test_evidence.py

## Next gate
Use an actual graphical desktop to collect and return the 13 images and comparative timing summaries. Assess V02/V04/V05/V06/V07/V08/V09/V10 fixture findings, then recover STAR07A for the blocked V01/V03 and source-exact production integration. Do not merge solely from native fixture results.
