function nvim() {
  local arg="$1"
  if [[ "$arg" =~ '^(.+):([0-9]+)(-[0-9]+)?$' ]]; then
    local file="${match[1]}"
    local line1="${match[2]}"
    command nvim "+${line1}" "$file"
  else
    command nvim "$@"
  fi
}

alias vi='nvim'
# Coding agents cannot answer interactive prompts in shell commands.
if [[ -z "$CLAUDECODE" && -z "$CODEX_CI" ]]; then
  alias mv='mv -iv'
  alias rm='rm -iv'
  alias cp='cp -iv'
fi
alias scp='scp -C'
alias ls='eza'
alias l='eza -l --git'
alias ad='pushd'
alias pd='popd'
alias cgr='cd $(gitroot)'

[ "$TERM" = "xterm-kitty" ] && alias ssh="kitty +kitten ssh"

if [[ `uname` == Darwin ]]; then
    alias top='top -o -cpu'
    alias l='eza -l --git'
else
   alias grep='grep --color=auto'
   alias fgrep='fgrep --color=auto'
   alias egrep='egrep --color=auto'
fi

if [[ -d ~/Documents/go ]]; then
   export GOPATH=~/Documents/go
elif [[ -d ~/go ]]; then
   export GOPATH=~/go
fi

export GIT_CEILING_DIRECTORIES=~
export VISUAL=nvim
export EDITOR=nvim
export PAGER=less

function fn() {
    find . -iname "*${*}*" | grep -v "~"
}

function mcd() {
    mkdir -pv ${1} && cd ${1}
}

export NVM_DIR=~/.nvm
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
alias pb='promptbox'

alias gp='git pull'
alias gcm='git commit -m'
alias gco-='git checkout -'
alias grc='git rebase --continue'

function apply-pb-diff() {
  cdgr;
  pbpaste | git apply
}

alias cps="gh copilot suggest -t shell"

alias za='zellij attach --create'
alias zl='zellij list-sessions'

# AWS

alias aws-whoami='aws sts get-caller-identity'

if [ -d ~/Documents/projects/llmutils ]; then
  export TIM_DIR=~/Documents/projects/llmutils
else
  export TIM_DIR=~/projects/llmutils
fi
# alias tim="$TIM_DIR/dist/tim"
alias timd="$TIM_DIR/src/tim/tim.ts"
alias timl="./src/tim/tim.ts"
# Not using prepare anymore since coding agents got better.
# function tim-prep-and-run() {
#   tim prepare --claude --next-ready "$@" && jj commit -m 'prepare plan' && tim run --next-ready "$@"
# }
#
# function tim-prep-and-run-codex() {
#   tim prepare --claude --next-ready "$@" && jj commit -m 'prepare plan' && ALLOW_ALL_TOOLS=true tim run -x codex-cli --next-ready "$@"
# }

function tim-gen-and-run-codex() {
  tim generate --claude --next-ready "$@" && jj commit -m 'generate plan' && ALLOW_ALL_TOOLS=true tim run -x codex-cli --next-ready "$@"
}

function tim-gen-and-run-claude() {
  tim generate --claude --next-ready "$@" && jj commit -m 'generate plan' && tim run "$@"
}


# Turbo
alias trl="turbo run --cache=local:rw"

# Temporarily unset claude alias so we can use the regular binary in the functions
unalias claude &> /dev/null

LLMUTILS_DIR=
if [ -d ~/Documents/projects/llmutils ]; then
  LLMUTILS_DIR=~/Documents/projects/llmutils
elif [ -d ~/projects/llmutils ]; then
  LLMUTILS_DIR=~/projects/llmutils
fi

alias baseclaude="ANTHROPIC_API_KEY= CLAUDE_CODE_NO_FLICKER=1 CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR=true CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY=1 claude --plugin-dir ${LLMUTILS_DIR}/claude-plugin"

function claudegr() {
  (
  cdgr
  baseclaude "$@"
  # printf '\e[?1004l';
  # printf '\e[=1u'
  )
}

function claudeprj() {
  (
  DIR=$(find-up .agentroot .git .jj)
  if [ -z "$DIR" ]; then
    cdgr
  else
    cd $(dirname "$DIR")
  fi
  baseclaude "$@"
  # printf '\e[>0u'
  # printf '\e[?1004l';
  )
}

function claudecwd() {
  baseclaude "$@"
  # printf '\e[>0u'
  # printf '\e[?1004l';
}

alias claude="claudeprj --model claude-opus-5-5"
alias claudef="claudeprj --model fable --effort low"
alias claudes="claudeprj --model sonnet"
alias claudeh="claudeprj --model haiku"

unalias codex &> /dev/null

function codexgr() {
  (
  cdgr
  AGENT=1 codex "$@"
  )
}

function codexprj() {
  (
  DIR=$(find-up .agentroot .git .jj)
  if [ -z "$DIR" ]; then
    cdgr
  else
    cd $(dirname "$DIR")
  fi
  AGENT=1 codex -c service_tier=fast "$@"
  )
}

alias codex="codexprj"
alias codexs="codexprj --model gpt-5.6-luna -c model_reasoning_effort=low"
alias codexm="codexprj --model gpt-5.6-luna -c model_reasoning_effort=medium"
alias codexlow="codexprj --model gpt-5.6-terra -c model_reasoning_effort=low"
alias codexhigh="codexprj --model gpt-5.6-sol -c model_reasoning_effort=high"
alias codexxhigh="codexprj --model gpt-5.6-sol -c model_reasoning_effort=xhigh"
alias codexfa="codexprj --full-auto"
alias codexyolo="codexprj --dangerously-bypass-approvals-and-sandbox"

function shelp() {
  echo "$@" | codex exec --skip-git-repo-check --model gpt-5.3-codex-spark --ephemeral -c model_reasoning_effort=low --sandbox read-only
}

function tim-codex-plan() {
  codex --model gpt-5.5 -c model_reasoning_effort=high "$(tim prompts generate-plan $@)"
}

function new-from-linear() {
  tim import "$@" && \
    jj bookmark create $(tim branch-name --latest) -r@
}

# wezterm
if [ -n "$WEZTERM_PANE" ]; then
  alias rename-workspace="wezterm cli rename-workspace"
fi

# find and replace
function preplace() {
  rg "$1" -l | xargs sed -i '' "s|$1|$2|g"
}

# alias pnpm='sfw pnpm'

function backup-db() {
  pg-create-from-snapshot "$1_bak" "$1"
}

function restore-db() {
  pg-create-from-snapshot "$1" "$1_bak"
}

source ~/.zsh-functions/jj.zsh
source ~/.zsh-functions/_tim
alias timwl="tim workspace list"
alias timws="tim_ws"
alias timwp="tim workspace push"

alias cl='chisel -p'

alias diff-review-guide='nvim "+edit review-guide.md" "+DiffviewOpenJson review-guide.json $(jj-base-commit)"'

alias activate-espressif="source ~/.espressif/tools/activate_idf_v6.1.sh"
