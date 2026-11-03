sudo apt install bash-completion kubectx

kubectl completion bash > ~/.bash_completion.sh

git clone https://github.com/jonmosco/kube-ps1.git ~/.kube-ps1

vim ~/.bashrc

source ~/.kube-ps1/kube-ps1.sh
PS1='$(kube_ps1)'$PS1
alias k=kubectl
source ~/.bash_completion.sh
