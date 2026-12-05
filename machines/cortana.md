# cortana — AI box — GIGABYTE B550M DS3H AC R2

**Role:** Local AI (Cortana) + the agent that helps run the lab  
**Status:** Building  
**Build phase:** Phase 8 (can start now)

## What this machine does

The AI box and Cortana's permanent home. It runs AI models on its own GPUs, and through n8n and Ansible it will report on the lab and help run it, without sending your data to the cloud.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | AI box — GIGABYTE B550M DS3H AC R2 |
| CPU | Ryzen 5 5600X (to buy) |
| RAM | 4 GB owned + 16 GB to buy |
| Storage | None yet — 2× M.2 + 4× SATA |
| Network | 1GbE + Wi-Fi 5 |
| OS | Ubuntu Server 24.04 |
| VLAN | 10 Management |
| IP address | TBD |

> GPU: GTX 1050 Ti + GTX 1050 now (6 GB total for Ollama), used RTX 3060 12GB later.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Nvidia driver + CUDA | GPU support | Native (apt) | Planned | Driver 580 for the 1050 Ti / 1050; newer for the 3060. |
| Ollama + Open WebUI | Local AI models + chat page | Bare metal | Planned | Cortana's brain. |
| Whisper + Piper | Speech-to-text + text-to-speech | Native (pip) | On hold | If you want voice. |
| MusicGen + ComfyUI + FFmpeg | Music + video creation | Native | On hold | See 📚 Ref - Music Video. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-11-29

- Motherboard bought: GIGABYTE B550M DS3H AC R2 (due 2026-12-01).
- Ryzen 5 2600 isn't supported on B550 → decided on a used Ryzen 5 5600X. The 2600 is now a spare.
- Stand-in GPUs: GTX 1050 Ti (4 GB) + GTX 1050 (2 GB). Ollama can split models across both (~6 GB).
- AI GPU plan: used RTX 3060 12GB (cheaper used than an RX 6700 XT, and CUDA works with every AI tool).
