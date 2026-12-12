function yi --description "AUR Helper Install (yay)"
    if not type -q yay
        echo "yay is not installed."
        return 1
    end

    set -l h yay

    set -l preview_cmd "$h -Si {} | bat --style=plain"

    set -l pkgs ($h -Slq | fzf --header="Install Packages ($h)" -m --preview=$preview_cmd --preview-window=up:60%)

    if test -n "$pkgs"
        echo "Installing: $pkgs"
        $h -S -- $pkgs
    else
        echo "Aborted."
    end
end