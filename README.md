# modular-shell-prompt

A modular bash prompt assembled from small sourced modules. Git branch and exit-status segments are refreshed by a `PROMPT_COMMAND` hook in `.bashrc`.

The sample config in `config/prompt.json` records the segment order and markers.

Clone and source it from your shell:

git clone https://github.com/lipsc4mb/modular-shell-prompt ~/.config/bash-prompt
printf '\nsource ~/.config/bash-prompt/.bashrc\n' >> ~/.bashrc

Run the checks with:

bash tests/run.sh
