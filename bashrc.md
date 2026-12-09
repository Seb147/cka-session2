# Prerequis

```
# kubectx : bascule rapide de contexte
sudo apt install bash-completion kubectx vim
```

# Actions

## Générer la completion kubectl

```
kubectl completion bash > ~/.kube-completion.sh
```

## Récupérer kube-ps1 pour afficher le contexte dans le prompt du shell

```
git clone https://github.com/jonmosco/kube-ps1.git ~/.kube-ps1
```

## Editer bashrc 

```
vim ~/.bashrc

# Ajouter ça en fin de fichier
alias ll='ls -l'
alias la='ls -A'

if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
fi

source ~/.kube-ps1/kube-ps1.sh
PS1='$(kube_ps1)'$PS1
alias k=kubectl
source ~/.kube-completion.sh

complete -o default -F __start_kubectl k
```

## Prise en compte des modifs sans quitter le shell en cours

```
source ~/.bashrc
```
