function yr --description "AUR Helper Remove (yay)"
    if not type -q yay
        echo "yay is not installed."
        return 1
    end

    set -l h yay

    set -l preview_cmd "$h -Qi {} | bat --style=plain"

    set -l pkgs ($h -Qsq | fzf --header="Remove Packages ($h)" -m --preview=$preview_cmd --preview-window=up:60%)

    if test -n "$pkgs"
        echo "Removing: $pkgs"
        read -P "Really remove? (y/N) " confirm
        if string match -qi "y" $confirm
            $h -Runs -- $pkgs
        else
            echo "Aborted."
        end
    else
        echo "Aborted."
    end
end