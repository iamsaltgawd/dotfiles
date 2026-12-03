# history
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt share_history hist_ignore_dups hist_ignore_space no_beep

# completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# keys
bindkey -e
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^H'      backward-kill-word
bindkey '^[[3;5~' kill-word
bindkey '^[[3~'   delete-char
bindkey '^[[H'    beginning-of-line
bindkey '^[[F'    end-of-line

WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'

# prompt
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats ' %F{8}(%b)%f'
setopt prompt_subst

PROMPT='%(?.%F{2}.%F{1})%(!.#.λ)%f '
RPROMPT='%F{8}%~%f${vcs_info_msg_0_}'

# aliases
alias ls='ls --color=auto'
alias ssh='TERM=xterm-256color ssh'
alias buildbox='podman run --rm -it -v ~/build:/work:z,U buildbox bash'

alias zyp="sudo zypper"
alias zypref="sudo zypper refresh"
alias zypdup="sudo zypper dup"
alias zypin="sudo zypper install"
alias zyprm="sudo zypper remove -u"
alias zypse="zypper search"
alias zyprep="zypper repos"

# functions
rimworld() {
  sudo setsebool selinuxuser_execheap 1
  {
    firejail --profile=rimworld "$HOME/Games/RimWorld/RimWorldLinux"
  } always {
    sudo setsebool selinuxuser_execheap 0
  }
}

vm() {
  local -x LIBVIRT_DEFAULT_URI=qemu:///system
  local action=$1 name=$2

  _vm_hv_up()    { systemctl is-active --quiet virtqemud.socket }
  _vm_hv_start() {
    sudo systemctl start virtqemud.socket virtnetworkd.socket virtstoraged.socket || return 1
    virsh net-start default &>/dev/null
    return 0
  }
  _vm_hv_stop()  {
    sudo systemctl stop virtqemud virtnetworkd virtstoraged \
      virtqemud.socket virtnetworkd.socket virtstoraged.socket
  }

  case "$action" in
    on)
      _vm_hv_start || { echo "error: hypervisor failed to start"; return 1 }
      if [[ -n $name ]]; then
        virsh start "$name" &>/dev/null || { echo "error: $name failed to start"; return 1 }
      fi
      echo "done"
      ;;
    off)
      if [[ -n $name ]]; then
        virsh shutdown "$name" &>/dev/null || { echo "error: $name failed to stop"; return 1 }
        local i=0
        while [[ "$(virsh domstate "$name" 2>/dev/null)" == "running" ]]; do
          (( i++ >=30 )) && { virsh destroy "$name" &>/dev/null; break }
          sleep 1
        done
        [[ -z "$(virsh list --name --state-running 2>/dev/null)" ]] && _vm_hv_stop
      else
        _vm_hv_stop
      fi
      echo "done"
      ;;
    "")
      if _vm_hv_up; then
        virt-manager --connect qemu:///system &>/dev/null &!
      else
        echo "error: hypervisor not running"
      fi
      ;;
    *)
      echo "usage: vm on|off [name]"
      ;;
  esac
}
