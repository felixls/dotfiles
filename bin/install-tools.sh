#!/bin/bash

# plugins: https://github.com/asdf-vm/asdf-plugins/tree/master/plugins

asdf plugin add neovim
asdf install neovim 0.11.7

asdf plugin add golang
asdf install golang 1.27.2

asdf plugin add nodejs
asdf install nodejs 24.12.0
asdf set nodejs 24.12.0

asdf plugin add helm
asdf install helm latest
asdf set helm latest

asdf plugin add kubectl
asdf install kubectl latest
asdf set kubectl latest

asdf plugin add k9s
asdf install k9s latest
asdf set k9s latest

asdf plugin add yq
asdf install yq latest
asdf set yq latest
