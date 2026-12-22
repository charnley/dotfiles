# Check operating system
ifeq '$(findstring ;,$(PATH))' ';' # Windows
	detected_OS := Windows
else
	detected_OS := $(shell uname 2>/dev/null || echo Unknown)
	detected_OS := $(patsubst CYGWIN%,Cygwin,$(detected_OS))
	detected_OS := $(patsubst MSYS%,MSYS,$(detected_OS))
	detected_OS := $(patsubst MINGW%,MSYS,$(detected_OS))
endif

ifeq ($(detected_OS),Darwin) # Mac OS X
	OS = osx
endif

ifeq ($(detected_OS),Linux) # Linux
	OS = deb
endif

HAS_ZSH := $(shell command -v zsh 2> /dev/null)

BIN_DEFAULT_FILES   := $(wildcard bin/*)
BIN_DEV_FILES       := $(wildcard bin.dev/*)
BIN_OSX_FILES       := $(wildcard bin.osx/*)
BIN_DEB_FILES       := $(wildcard bin.deb/*)
BIN_DEB_X_FILES     := $(wildcard bin.deb.x/*)
BIN_HPC_FILES       := $(wildcard bin.hpc/*)

BIN_DEFAULT_TARGETS := $(patsubst bin/%,$(HOME)/bin/%,$(BIN_DEFAULT_FILES))
BIN_DEV_TARGETS     := $(patsubst bin.dev/%,$(HOME)/bin/%,$(BIN_DEV_FILES))
BIN_OSX_TARGETS     := $(patsubst bin.osx/%,$(HOME)/bin/%,$(BIN_OSX_FILES))
BIN_DEB_TARGETS     := $(patsubst bin.deb/%,$(HOME)/bin/%,$(BIN_DEB_FILES))
BIN_DEB_X_TARGETS   := $(patsubst bin.deb.x/%,$(HOME)/bin/%,$(BIN_DEB_X_FILES))
BIN_HPC_TARGETS     := $(patsubst bin.hpc/%,$(HOME)/bin/%,$(BIN_HPC_FILES))

# Agent skills: one symlink per skill dir. ~/.agents/skills is read by pi,
# opencode and codex; Claude Code only reads ~/.claude/skills.
SKILL_NAMES         := $(notdir $(patsubst %/,%,$(dir $(wildcard skills/*/SKILL.md))))
SKILL_DIRS          := $(HOME)/.agents/skills $(HOME)/.claude/skills

.PHONY: all bin dotfiles skills

all: dotfiles bin

#
# Directories
#

${HOME}/bin:
	mkdir -p $@

#
# Executables
#

${HOME}/bin/vim:
	ln -fs `pwd`/bin.$(OS)/vim ${HOME}/bin/vim

${HOME}/opt/neovim: ${HOME}/opt/nvm
	bash setup.$(OS)/install-neovim.sh

${HOME}/opt/tmux:
	bash ./setup/install-tmux-compile.sh 1> /dev/null
	bash ./setup/install-tmux-tpm.sh
	bash ./setup/install-tmux-plugins.sh

${HOME}/opt/nvm:
	bash ./setup/install-node-nvm.sh

${HOME}/bin/zsh:
	bash ./setup/install-zsh.sh

${HOME}/.oh-my-zsh:
	bash ./setup/install-zsh-ohmyzsh.sh
	bash ./setup/install-zsh-ohmyzsh-plugins.sh

#
# Bin folder
#

bin:
	$(MAKE) ${HOME}/bin
	$(MAKE) install-bin
	$(MAKE) install-bin-$(OS)
	$(MAKE) install-bin-dev

install-bin: $(BIN_DEFAULT_TARGETS)
install-bin-dev: $(BIN_DEV_TARGETS)
install-bin-deb: $(BIN_DEB_TARGETS)
install-bin-deb-x: $(BIN_DEB_X_TARGETS)
install-bin-osx: $(BIN_OSX_TARGETS)
install-bin-hpc: $(BIN_HPC_TARGETS)

$(HOME)/bin/%: bin/%
	ln -s $(CURDIR)/bin/$* $@

$(HOME)/bin/%: bin.dev/%
	ln -s $(CURDIR)/bin.dev/$* $@

$(HOME)/bin/%: bin.osx/%
	ln -s $(CURDIR)/bin.osx/$* $@

$(HOME)/bin/%: bin.deb/%
	ln -s $(CURDIR)/bin.deb/$* $@

$(HOME)/bin/%: bin.deb.x/%
	ln -s $(CURDIR)/bin.deb.x/$* $@

$(HOME)/bin/%: bin.hpc/%
	ln -s $(CURDIR)/bin.hpc/$* $@

#
# Agent skills
#

skills:
	for d in $(SKILL_DIRS); do \
		mkdir -p $$d; \
		for s in $(SKILL_NAMES); do ln -sfn $(CURDIR)/skills/$$s $$d/$$s; done; \
	done

#
# Dotfiles
#

dotfiles: dotfiles-defaults

dotfiles-defaults: ${HOME}/.bashrc ${HOME}/.bash_profile ${HOME}/.bash_aliases ${HOME}/.bash_paths ${HOME}/.condarc ${HOME}/.gitconfig ${HOME}/.tmux.conf ${HOME}/.tmux-osx ${HOME}/.tmux-linux ${HOME}/.config/nvim/init.lua ${HOME}/.config/nvim/lua ${HOME}/.vsnip ${HOME}/.zshrc ${HOME}/.config/alacritty ${HOME}/.config/neofetch ${HOME}/.hushlogin ${HOME}/.moc/themes

${HOME}/.%:
	test -f $@ && mv $@ $@.bk;:
	mkdir -p $(dir $@)
	ln -s $(CURDIR)/$< $@

${HOME}/.bash_aliases: ./dot/bash_aliases
${HOME}/.bash_paths: ./dot/bash_paths
${HOME}/.bash_profile: ./dot/bash_profile
${HOME}/.bashrc: ./dot/bashrc
${HOME}/.condarc: ./dot/condarc
${HOME}/.gitconfig: ./dot/gitconfig
${HOME}/.hushlogin: ./dot/hushlogin
${HOME}/.tmux-linux: ./dot/tmux.linux.conf
${HOME}/.tmux-osx: ./dot/tmux.osx.conf
${HOME}/.tmux.conf: ./dot/tmux.conf
${HOME}/.zshrc: ./dot/zshrc
${HOME}/.ssh/config: ./dot/ssh_config

${HOME}/.config/neofetch: ./dot/neofetch
${HOME}/.config/alacritty: ./dot/alacritty
${HOME}/.moc/themes:
	mkdir -p $(dir $@)
	ln -sf $(CURDIR)/dot/mocp_themes $@
${HOME}/.config/nvim/init.lua: ./dot/neovim/init.lua
${HOME}/.config/nvim/lua: ./dot/neovim/lua
${HOME}/.vsnip: ./dot/neovim/snippets

dotfiles-deb: dotfiles ${HOME}/.inputrc

${HOME}/.config/alacritty/alacritty-local.toml: $(CURDIR)/dot/alacritty/alacritty-$(OS).toml
${HOME}/.inputrc: ./dot.deb/inputrc

dotfiles-deb-x: dotfiles-deb ${HOME}/.Xresources ${HOME}/.config/dunst/dunstrc ${HOME}/.config/i3status/config ${HOME}/.config/i3/config ${HOME}/.config/rofi/config.rasi ${HOME}/.xprofile ${HOME}/.config/alacritty/alacritty-local.toml ${HOME}/.config/hypr/hyprland.conf ${HOME}/.config/hypr/hyprlock.conf ${HOME}/.config/hypr/hypridle.conf ${HOME}/.config/waybar/config ${HOME}/.config/waybar/style.css install-bin-deb-x

${HOME}/.xprofile: ./dot.deb.x/xprofile
${HOME}/.Xresources: ./dot.deb.x/Xresources
${HOME}/.config/dunst/dunstrc: ./dot.deb.x/dunstrc
${HOME}/.config/i3status/config: ./dot.deb.x/i3status
${HOME}/.config/i3/config: ./dot.deb.x/i3config
${HOME}/.config/rofi/config.rasi: ./dot.deb.x/rofi/config.rasi
${HOME}/.config/wireplumber/wireplumber.conf.d/50-usb-audio.conf: ./dot.deb.x/wireplumber/50-usb-audio.conf
	mkdir -p $(dir $@)
	ln -sf $(CURDIR)/$< $@

${HOME}/.config/hypr/hyprland.conf: ./dot.deb.x/hypr/hyprland.conf
	mkdir -p $(dir $@)
	ln -sf $(CURDIR)/$< $@

${HOME}/.config/hypr/hyprlock.conf: ./dot.deb.x/hypr/hyprlock.conf
	mkdir -p $(dir $@)
	ln -sf $(CURDIR)/$< $@

${HOME}/.config/hypr/hypridle.conf: ./dot.deb.x/hypr/hypridle.conf
	mkdir -p $(dir $@)
	ln -sf $(CURDIR)/$< $@

${HOME}/.config/waybar/config: ./dot.deb.x/waybar/config
	mkdir -p $(dir $@)
	ln -sf $(CURDIR)/$< $@

${HOME}/.config/waybar/style.css: ./dot.deb.x/waybar/style.css
	mkdir -p $(dir $@)
	ln -sf $(CURDIR)/$< $@

dotfiles-osx: dotfiles ${HOME}/.ssh ${HOME}/.ssh/config ${HOME}/.config/alacritty/alacritty-local.toml
dotfiles-osx-yabai: ${HOME}/.yabairc ${HOME}/.skhdrc
dotfiles-osx-aerospace: ${HOME}/.config/aerospace/aerospace.toml ${HOME}/.bordersrc

${HOME}/.config/aerospace/aerospace.toml: ./dot.osx/aerospace.toml
${HOME}/.bordersrc: ./dot.osx/bordersrc
${HOME}/.yabairc: ./dot.osx/yabairc
${HOME}/.skhdrc: ./dot.osx/skhdrc

#
# Installers
#

${HOME}/.fzf:
	bash ./setup/install-fzf.sh

${HOME}/bin/zk:
	bash ./setup/install-zettelkasten.sh

install: dotfiles-$(OS) bin ${HOME}/opt/neovim ${HOME}/.fzf ${HOME}/opt/tmux $(if $(HAS_ZSH),${HOME}/.oh-my-zsh)

install-deb-x: install-apt-x install dotfiles-deb-x install-dev-envs install-fonts install-fonts-post-deb

install-osx:
	bash ./setup.osx/install-homebrew.sh
	$(MAKE) install-brew-packages
	$(MAKE) install-brew-i3like

install-laptop: install-apt-x install-fonts

#
# Apt packages
#

install-apt:
	sudo apt install $$(cat ./lists/packages.apt) -y

install-apt-x: install-apt
	sudo apt install $$(cat ./lists/packages.apt.x) -y

#
# Fonts
#

install-fonts:
	bash ./fonts/install-mononoki.sh
	bash ./fonts/install-fira-sans.sh
	bash ./fonts/install-fontawesome6.sh
	command -v fc-cache > /dev/null 2>&1 && fc-cache -f || true

install-fonts-post-deb:
	fc-cache -f -v

#
# Languages
#

has-go: ${HOME}/opt/go
has-rust: ${HOME}/.cargo

${HOME}/opt/go:
	bash ./setup/install-go.sh

${HOME}/.cargo:
	bash ./setup/install-rust.sh

install-dev-langs: has-rust ${HOME}/opt/nvm
	bash ./setup/install-node-nvm.sh
	bash ./setup/install-node-default.sh
	bash ./setup/install-python-uv.sh
	# bash ./setup/install-lua.sh
	bash ./setup/install-go.sh

install-dev-envs: install-dev-langs
	bash ./setup/install-neovim-language_servers.sh
	bash ./setup/install-opencode.sh

install-rust-packages:
	xargs cargo install < ./lists/packages.rust

install-go-packages:
	xargs -I{} go install {} < ./lists/packages.go

install-brew-packages:
	brew bundle --file ./lists/gnu.Brewfile

install-brew-i3like:
	brew bundle --file ./lists/i3like.Brewfile

#
# Clean
#

clean-symlinks:
	# TODO if there and is symlink, rm. For example, if symlink points to dotfiles, but is deprecated

clean: clean-symlinks

clean-neovim:
	mkdir -p ~/tmp/trash/
	mv ~/opt/neovim/ ~/tmp/trash/
	mv ~/bin/vim ~/tmp/trash/
	mv ~/.local/share/nvim/ ~/tmp/trash/
	rm -rf ~/tmp/trash/

#
# Misc
#

format:
	pre-commit run --all-files


# For some of the dotfile python script
.venv:
	uv venv
	uv pip install pip yt-dlp pyautogui

