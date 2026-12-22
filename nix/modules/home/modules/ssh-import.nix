{
  lib,
  secrets,
  isDarwin,
  params,
  ...
}: let
  home = params.home;
in {
  services.ssh-agent.enable = true;
  # Import SSH key on setup
  home.activation.importSSHKey = lib.hm.dag.entryAfter ["writeBoundary"] ''
    set +o nounset

    if [ -n "$VERBOSE" ]; then
      echo "Setting up SSH key..."
    fi

    # Ensure SSH directory exists with correct permissions
    mkdir -p ${home}/.ssh
    chmod 700 ${home}/.ssh

    # Create the ed25519 keys
    echo "${secrets.ssh.legacy.privateKey}" > ${home}/.ssh/${secrets.ssh.legacy.name}
    echo "${secrets.ssh.legacy.publicKey}" > ${home}/.ssh/${secrets.ssh.legacy.name}.pub
    echo "${secrets.ssh.pq_git.privateKey}" > ${home}/.ssh/${secrets.ssh.pq_git.name}
    echo "${secrets.ssh.pq_git.publicKey}" > ${home}/.ssh/${secrets.ssh.pq_git.name}.pub
    echo "${secrets.ssh.pq_git_signing.privateKey}" > ${home}/.ssh/${secrets.ssh.pq_git_signing.name}
    echo "${secrets.ssh.pq_git_signing.publicKey}" > ${home}/.ssh/${secrets.ssh.pq_git_signing.name}.pub

    # Set correct permissions
    chmod 600 ${home}/.ssh/${secrets.ssh.legacy.name}
    chmod 644 ${home}/.ssh/${secrets.ssh.legacy.name}.pub
    chmod 600 ${home}/.ssh/${secrets.ssh.pq_git.name}
    chmod 644 ${home}/.ssh/${secrets.ssh.pq_git.name}.pub
    chmod 600 ${home}/.ssh/${secrets.ssh.pq_git_signing.name}
    chmod 644 ${home}/.ssh/${secrets.ssh.pq_git_signing.name}.pub

    if [ -n "$VERBOSE" ]; then
      echo "SSH key setup completed."
    fi
  '';

  # Create ssh config file
  home.file.".ssh/config".text = secrets.ssh.config;

  programs.zsh.initContent = ''
    unset SSH_ASKPASS

    ${lib.optionalString (!isDarwin) ''
      # Add SSH key to agent if not already added
      if [ -z "$SSH_AUTH_SOCK" ] || ! ssh-add -l | grep -q "$(ssh-keygen -lf ${home}/.ssh/${secrets.ssh.legacy.name}.pub | awk '{print $2}')"; then
        ssh-add ${home}/.ssh/${secrets.ssh.legacy.name} 2>/dev/null || true
      fi
      if [ -z "$SSH_AUTH_SOCK" ] || ! ssh-add -l | grep -q "$(ssh-keygen -lf ${home}/.ssh/${secrets.ssh.pq_git.name}.pub | awk '{print $2}')"; then
        ssh-add ${home}/.ssh/${secrets.ssh.pq_git.name} 2>/dev/null || true
      fi
      if [ -z "$SSH_AUTH_SOCK" ] || ! ssh-add -l | grep -q "$(ssh-keygen -lf ${home}/.ssh/${secrets.ssh.pq_git_signing.name}.pub | awk '{print $2}')"; then
        ssh-add ${home}/.ssh/${secrets.ssh.pq_git_signing.name} 2>/dev/null || true
      fi
    ''}
  '';
}
