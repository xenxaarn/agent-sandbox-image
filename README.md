# agent-sandbox-image

Ubuntu 24.04 (`x86_64`) Firecracker `ext4` rootfs image preloaded with Python 3.12, Node.js 22, LibreOffice, TeX Live, Pandoc, Playwright Chromium, and document/media tooling for sandboxed LLM execution.

## Included Stack

- **System:** Ubuntu 24.04 (`x86_64`), `systemd`, root-only (`24G` sparse `ext4` image, ~17 GiB free)
- **Runtimes & Build Tools:** Python 3.12 (`pip`, `pipx`, `venv`), Node.js 22 (`npm`), `build-essential`, OpenJDK 21 JRE (headless), `perl`, `git`
- **Documents & Media:** LibreOffice (`Writer`, `Calc`, `Impress`, `Draw`, `unoserver`), `pandoc`, TeX Live (`xelatex`, `latexmk`, `texlive-latex-extra`), `wkhtmltopdf`, `poppler-utils`, `qpdf`, `pdftk-java`, `tesseract-ocr` (English + OSD), `ffmpeg`, ImageMagick 6, `graphviz`, `xvfb`
- **Fonts:** Noto CJK, Noto Color Emoji, Liberation, DejaVu, Inter, Carlito, Caladea
- **Browsers:** Playwright Chromium, headless shell, and `ffmpeg` in `/opt/pw-browsers`
- **Python & npm:** Data/ML, computer vision, PDF/Office processing, Markdown linting, Mermaid CLI (`mmdc`), React, TypeScript
- **Directories:** `/mnt/user-data/{uploads,outputs,tool_results}`, `/mnt/skills/{public,examples,plugins}`, `/mnt/transcripts`, `/mnt/attach`, `/mnt/sandboxing/model_tools_env`

## Download Prebuilt Image

```bash
./download-rootfs.sh
```

## Build from Source (Linux)

```bash
sudo ./build-rootfs.sh
```

## Notes

- **Kernel not included.** This is a rootfs only; supply your own Firecracker-compatible `vmlinux` and boot config. No network is configured in the image (set it via kernel `ip=` args or add a networkd unit).
- **Insecure by design.** `root` has an empty password, SSH allows root and empty-password login, and the serial console auto-logs in as root. Never expose the VM to an untrusted network.
- Set `GH_TOKEN` to avoid GitHub API rate limits in `download-rootfs.sh`.
