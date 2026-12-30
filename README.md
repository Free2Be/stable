# stable
Self-hosted Stable Diffusion for a GTX 1080 Ti: [Forge](https://github.com/lllyasviel/stable-diffusion-webui-forge) in Docker, with a web page and an AUTOMATIC1111-style API that other apps can use.

## Set up
Needs Linux, Docker 28.3 or newer, about 20 GB of disk, NVIDIA driver 580 (the last branch that supports the 1080 Ti) and `nvidia-container-toolkit`. `nvidia-ctk cdi list` should show `nvidia.com/gpu=all`. The container runs as user 1000, so that user must own this folder.

```sh
cp .env.example .env     # set BIND_IP to your LAN address to allow other devices
./get-models.sh          # about 7.3 GB, checksums verified
docker compose up -d --build
```
Then open port 7860. **There is no login**, so keep it on your own network and never behind a public tunnel.

## Use
- Start/stop: `docker compose up -d` / `docker compose stop`. Logs: `docker compose logs -f`
- More models go in `models/Stable-diffusion/`, LoRAs in `models/Lora/`
- API: `POST /sdapi/v1/txt2img`, docs at `/docs`
- `POST /image-check {"image": "<base64>"}` returns an `nsfw` score from 0 to 1, so apps can hold back unsuitable pictures

| 832x1216 on a 1080 Ti | Steps | CFG | Sampler | Scheduler |
|---|---|---|---|---|
| Fast, about 30 s; add `<lora:sdxl_lightning_8step_lora:1>` to the prompt | 8 | 1.5 | Euler | SGM Uniform |
| Best, about 80 s | 25 | 5 | DPM++ 2M SDE | Karras |

Leave compute at the default 32-bit: `--all-in-fp16` was more than twice as slow on this card.

Models have their own licences (both here are OpenRAIL++). Forge is AGPL-3.0 and is downloaded at build time.
