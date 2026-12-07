FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers \
    PUPPETEER_SKIP_DOWNLOAD=true \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    PATH="/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# 1. Base system, init (for Firecracker boot), languages & build tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    systemd systemd-sysv dbus udev iproute2 iputils-ping ca-certificates curl gnupg \
    openssh-server \
    python3 python3-pip python3-venv python3-dev pipx \
    build-essential openjdk-21-jre-headless perl git \
    && rm -rf /var/lib/apt/lists/*

# 2. Node.js 22
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# 3. Documents, media, TeX Live, fonts, and system libs for Python/CV/Audio
RUN apt-get update && apt-get install -y --no-install-recommends \
    libreoffice-writer libreoffice-calc libreoffice-impress libreoffice-draw libreoffice-common \
    pandoc wkhtmltopdf poppler-utils qpdf pdftk-java \
    texlive-xetex latexmk texlive-latex-extra texlive-fonts-recommended \
    tesseract-ocr tesseract-ocr-eng tesseract-ocr-osd \
    ffmpeg imagemagick graphviz xvfb \
    ghostscript libportaudio2 libmagickwand-dev libgl1 libglib2.0-0 \
    fonts-noto-cjk fonts-noto-color-emoji fonts-liberation fonts-dejavu \
    fonts-inter fonts-crosextra-carlito fonts-crosextra-caladea \
    && rm -rf /var/lib/apt/lists/*

# 4. Python packages (Playwright pinned to match npm so one browser build serves both)
ARG PLAYWRIGHT_VERSION=1.65.2
RUN pip3 install --no-cache-dir \
    numpy pandas scipy scikit-learn scikit-image matplotlib seaborn sympy networkx \
    onnxruntime mediapipe \
    opencv-contrib-python-headless pillow Wand imageio tifffile \
    python-docx python-pptx openpyxl xlsxwriter pypdf pikepdf pdfplumber pdfminer.six \
    pypdfium2 reportlab camelot-py tabula-py img2pdf pdf2image pytesseract pdfkit unoserver \
    markitdown magika mkdocs mkdocs-material Markdown beautifulsoup4 lxml graphviz \
    Flask requests playwright==${PLAYWRIGHT_VERSION} cryptography PyYAML Jinja2 sounddevice

# 5. Global npm packages
RUN npm install -g --no-audit --no-fund \
    docx pptxgenjs pdf-lib pdfjs-dist markdown-pdf marked @mermaid-js/mermaid-cli \
    markdownlint-cli markdownlint-cli2 remark-cli \
    react react-dom react-icons sharp typescript ts-node tsx playwright@${PLAYWRIGHT_VERSION} \
    graphviz markdown-toc \
    && npm cache clean --force

# 6. Playwright Chromium, headless shell, and ffmpeg in /opt/pw-browsers
RUN npx playwright install chromium \
    && npx playwright install-deps chromium \
    && rm -rf /var/lib/apt/lists/*

# 7. Mount points & model_tools_env directory
RUN mkdir -p \
    /mnt/user-data/uploads /mnt/user-data/outputs /mnt/user-data/tool_results \
    /mnt/skills/public /mnt/skills/examples /mnt/skills/plugins \
    /mnt/transcripts /mnt/attach /mnt/sandboxing/model_tools_env

# 8. Runtime env (Dockerfile ENV is lost on `docker export`, so persist it in the rootfs)
RUN printf '%s\n' \
    'PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"' \
    'PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers' \
    'PIP_BREAK_SYSTEM_PACKAGES=1' \
    'NODE_PATH=/usr/lib/node_modules' > /etc/environment

# 9. Root-only setup (no sudo) + clean machine-id for Firecracker
RUN passwd -d root \
    && sed -i 's/#PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/#PermitEmptyPasswords.*/PermitEmptyPasswords yes/' /etc/ssh/sshd_config \
    && truncate -s 0 /etc/machine-id
