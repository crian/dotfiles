function fpr --description "Flatpak Remove (fzf)"
    if not type -q flatpak
        echo "flatpak is not installed."
        return 1
    end

    set -l preview_cmd "flatpak info {1} | bat --style=plain"

    set -l sel (flatpak list --app --columns=application,name \
        | fzf --header="Remove Flatpaks" -m --delimiter=\t --with-nth=2,1 \
              --preview=$preview_cmd --preview-window=up:60%)

    if test -n "$sel"
        set -l apps
        for line in $sel
            set -a apps (string split -f1 \t -- $line)
        end
        echo "Removing: $apps"
        read -P "Really remove? (y/N) " confirm
        if string match -qi "y" $confirm
            flatpak uninstall -- $apps
        else
            echo "Aborted."
        end
    else
        echo "Aborted."
    end
end
