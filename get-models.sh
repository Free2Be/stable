#!/bin/sh
# Downloads the model and the speed add-on (about 7.3 GB) and verifies them. Safe to run again.
set -eu
cd "$(dirname "$0")"
get() { # folder, file, url, sha256
  mkdir -p "models/$1"; f="models/$1/$2"
  if [ -f "$f" ]; then echo "$4  $f" | sha256sum -c; return; fi
  curl -fL --retry 5 -C - -o "$f.part" "$3"
  echo "$4  $f.part" | sha256sum -c
  mv "$f.part" "$f"
}
get Stable-diffusion RealVisXL_V5.0_fp16.safetensors https://huggingface.co/SG161222/RealVisXL_V5.0/resolve/ac93e0dda1f6d448cae19bbfab8c5e720a5e48bc/RealVisXL_V5.0_fp16.safetensors 6a35a7855770ae9820a3c931d4964c3817b6d9e3c6f9c4dabb5b3a94e5643b80
get Lora sdxl_lightning_8step_lora.safetensors https://huggingface.co/ByteDance/SDXL-Lightning/resolve/c9a24f48e1c025556787b0c58dd67a091ece2e44/sdxl_lightning_8step_lora.safetensors 5aa30d94cdf7950a8b53a693682650ee061eddb128c5435a8f88defea73b2ac6
# Same face between pictures (IP-Adapter FaceID for SDXL), about 1.4 GB. Needs the ControlNet extension and insightface.
get ControlNet ip-adapter-faceid_sdxl.bin https://huggingface.co/h94/IP-Adapter-FaceID/resolve/main/ip-adapter-faceid_sdxl.bin f455fed24e207c878ec1e0466b34a969d37bab857c5faa4e8d259a0b4ff63d7e
get Lora ip-adapter-faceid_sdxl_lora.safetensors https://huggingface.co/h94/IP-Adapter-FaceID/resolve/main/ip-adapter-faceid_sdxl_lora.safetensors 4fcf93d6e8dc8dd18f5f9e51c8306f369486ed0aa0780ade9961308aff7f0d64
