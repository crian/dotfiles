function fpi --description "Flatpak Install (fzf)"
    if not type -q flatpak
        echo "flatpak is not installed."
        return 1
    end

    set -l preview_cmd "flatpak remote-info {3} {1} | bat --style=plain"

    set -l sel (flatpak remote-ls --app --columns=application,name,origin \
        | fzf --header="Install Flatpaks" -m --delimiter=\t --with-nth=2,1 \
              --preview=$preview_cmd --preview-window=up:60%)

    if test -n "$sel"
        set -l apps
        for line in $sel
            set -a apps (string split -f1 \t -- $line)
        end
        echo "Installing: $apps"
        flatpak install -- $apps
    else
        echo "Aborted."
    end
end
