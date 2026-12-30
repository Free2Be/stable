# Stable Diffusion WebUI Forge, pinned. torch 2.3.1/cu121 still supports the GTX 1080 Ti (Pascal).
FROM python:3.10-slim-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends git build-essential cmake libgl1 libglib2.0-0 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -u 1000 sd && mkdir /app /venv && chown sd:sd /app /venv \
 && echo 'setuptools<70' > /etc/pip-constraint.txt
# The constraint is for old source packages needing pkg_resources, which newer setuptools dropped
ENV PIP_NO_CACHE_DIR=1 PIP_CONSTRAINT=/etc/pip-constraint.txt PYTHONUNBUFFERED=1 PATH=/venv/bin:$PATH
USER sd
RUN python -m venv /venv && pip install 'setuptools<70' wheel
RUN pip install torch==2.3.1+cu121 torchvision==0.18.1+cu121 --extra-index-url https://download.pytorch.org/whl/cu121
WORKDIR /app
RUN git init -q . && git remote add origin https://github.com/lllyasviel/stable-diffusion-webui-forge \
 && git fetch -q --depth 1 origin dfdcbab685e57677014f05a3309b48cc87383167 && git checkout -q FETCH_HEAD \
 && printf 'setuptools<70\nnumpy==1.26.2\nopencv-python<4.12\nopencv-contrib-python<4.12\nmediapipe==0.10.14\nscipy<1.14\nmatplotlib<3.10\nonnxruntime<1.20\nPillow==9.5.0\n' > /home/sd/constraints.txt \
 && PIP_CONSTRAINT=/home/sd/constraints.txt python launch.py --skip-torch-cuda-test --exit \
 && python -c "import numpy, skimage.exposure, cv2, transformers, gradio; assert numpy.__version__ == '1.26.2'"
RUN pip install joblib bitsandbytes==0.45.3 "numpy==1.26.2"
# FaceID support: the IP-Adapter module needs insightface, which ships as a source build.
# Pin pydantic back afterwards: insightface drags in a pydantic that the pinned fastapi cannot use.
RUN PIP_CONSTRAINT=/home/sd/constraints.txt pip install insightface==0.7.3 onnxruntime==1.19.2 \
 && pip install pydantic==2.8.2 \
 && python -c "import insightface, onnxruntime, pydantic; print('insightface', insightface.__version__, 'pydantic', pydantic.VERSION)"
EXPOSE 7860
CMD ["python", "launch.py", "--skip-prepare-environment", "--listen", "--port", "7860", "--api", "--data-dir", "/data", "--no-download-sd-model", "--disable-console-progressbars"]
