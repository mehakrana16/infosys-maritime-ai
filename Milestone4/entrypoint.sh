#!/bin/sh
# FreightQuote AI - Milestone 4: decides the AI mode from the hardware, then starts the app.
#   AI_MODE=auto (default)   GPU with 12 GB or more        -> FULL  (Qwen + NLLB-200 in 16-bit on the GPU)
#                            GPU with 4 to 11 GB, or CPU only with 16 GB RAM -> LITE (4-bit on the GPU, or GGUF Q4 on the CPU)
#                            anything smaller                -> OFF   (no AI models; the Copilot still answers from SQL, taught answers and RAG)
#   AI_MODE=full|lite|off    your choice is obeyed (gpu.py steps down FULL -> LITE -> OFF if a model does not fit, it never crashes)
set -e
MODE="${AI_MODE:-auto}"
VRAM_MB=0
if command -v nvidia-smi >/dev/null 2>&1; then
  VRAM_MB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -n 1 | tr -d ' \r' || true)
  case "$VRAM_MB" in ''|*[!0-9]*) VRAM_MB=0 ;; esac
fi
RAM_MB=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)
for f in /sys/fs/cgroup/memory.max /sys/fs/cgroup/memory/memory.limit_in_bytes; do   # a docker --memory limit counts, not the host RAM
  if [ -r "$f" ]; then
    v=$(cat "$f" 2>/dev/null || echo max)
    case "$v" in ''|*[!0-9]*) ;; *) lim=$((v / 1048576)); if [ "$lim" -lt "$RAM_MB" ]; then RAM_MB=$lim; fi ;; esac
  fi
done

if [ "$MODE" = "auto" ]; then
  if   [ "$VRAM_MB" -ge 11500 ]; then PICK=full; WHY="GPU with ${VRAM_MB} MiB (12 GB or more)"
  elif [ "$VRAM_MB" -ge 3500 ];  then PICK=lite; WHY="GPU with ${VRAM_MB} MiB (4 to 11 GB)"
  elif [ "$RAM_MB" -ge 15500 ];  then PICK=lite; WHY="CPU only, ${RAM_MB} MB RAM (16 GB or more)"
  else PICK=off; WHY="no usable GPU and only ${RAM_MB} MB RAM"; fi
  export AI_MODE_AUTO_PICK="$PICK" AI_MODE_AUTO_WHY="$WHY"
  echo "[entrypoint] AI_MODE=auto -> $PICK  ($WHY)"
else
  echo "[entrypoint] AI_MODE=$MODE (set by you); GPU ${VRAM_MB} MiB, RAM ${RAM_MB} MB"
fi
exec "$@"
