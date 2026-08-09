#!/bin/bash
# =============================================
# setup_gitbash_logging.sh
# Kaam: Git Bash ka har session automatic log ho
#       Commands + Output dono save hote hain
# Chalane ka tarika: bash ~/setup_gitbash_logging.sh
# =============================================

LOG_DIR="$HOME/bash_logs"

# ── Step 1: Log folder banao ──────────────────────────────────
mkdir -p "$LOG_DIR"
echo "✅ Log folder ready: $LOG_DIR"

# ── Step 2: Purani history abhi backup karo ───────────────────
if [ -f ~/.bash_history ]; then
    cp ~/.bash_history "$LOG_DIR/old_history_backup_$(date +%Y-%m-%d_%H-%M-%S).txt"
    echo "✅ Purani history backup ho gayi"
fi

# ── Step 3: .bashrc mein logging code add karo ────────────────
BASHRC="$HOME/.bashrc"

# Pehle check karo kahin pehle se add to nahi hai
if grep -q "Auto Session Logging" "$BASHRC" 2>/dev/null; then
    echo "⚠️  Logging pehle se set hai, skip kar raha hoon"
else
    cat >> "$BASHRC" << 'BASHRC_EOF'

# ── Auto Session Logging ──────────────────────────────────────
# Commands + Output dono save hote hain
LOG_DIR="$HOME/bash_logs"
mkdir -p "$LOG_DIR"

# Har session ki alag file banti hai
SESSION_LOG="$LOG_DIR/session_$(date +%Y-%m-%d_%H-%M-%S).txt"

# Ye line commands aur unka output dono capture karti hai
exec > >(tee -a "$SESSION_LOG") 2>&1

# History settings - timestamps ke saath
export HISTSIZE=50000
export HISTFILESIZE=100000
export HISTTIMEFORMAT="%d/%m/%Y %H:%M:%S  "
export HISTCONTROL=ignoredups:erasedups
shopt -s histappend

# Har command ke baad history turant save ho
PROMPT_COMMAND="history -a; $PROMPT_COMMAND"

echo "📝 Session log save ho raha hai: $SESSION_LOG"
# ── Auto Session Logging End ──────────────────────────────────
BASHRC_EOF

    echo "✅ .bashrc mein logging add ho gaya"
fi

# ── Step 4: Abhi ka session bhi log karo ──────────────────────
CURRENT_LOG="$LOG_DIR/session_$(date +%Y-%m-%d_%H-%M-%S).txt"

# Script log karna shuru karo
script -a -q "$CURRENT_LOG" /dev/null &
SCRIPT_PID=$!

echo "✅ Abhi ka session bhi log ho raha hai"

# ── Step 5: Summary ───────────────────────────────────────────
echo ""
echo "==========================================="
echo "  ✅ Setup Complete!"
echo "==========================================="
echo "  Log folder  : $LOG_DIR"
echo "  Log format  : session_YYYY-MM-DD_HH-mm-ss.txt"
echo "  Kya save    : Commands + Output dono"
echo "  Kab se      : Ab se har naya Git Bash session"
echo "==========================================="
echo ""
echo "▶  Reload karo:"
echo "   source ~/.bashrc"
echo ""
echo "📂 Logs dekhne ke liye:"
echo "   explorer \$(cygpath -w ~/bash_logs)"
echo ""
echo "📄 Latest log dekhne ke liye:"
echo "   cat \$(ls -t ~/bash_logs/session_*.txt | head -1)"
