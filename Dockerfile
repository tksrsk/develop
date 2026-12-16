FROM greyltc/archlinux-aur

# Install packages
ADD mirrorlist /etc/pacman.d/mirrorlist
RUN sed -i '/^\[options\]/a DisableSandbox' /etc/pacman.conf
RUN aur-install -yy
RUN aur-install diffutils procps-ng openssh man-db gawk
RUN aur-install gcc clang make cmake automake autoconf pkgconf m4 gettext ninja zig
RUN aur-install neovim tree-sitter-cli fish unzip git wget ripgrep mariadb-clients sqlite
RUN aur-install docker docker-compose
RUN aur-install php composer
RUN aur-install python python-pip
RUN aur-install nodejs npm
RUN aur-install ruby
RUN aur-install perl
RUN aur-install go
RUN aur-install mono

# Neovim Clients
RUN aur-install python-pynvim nodejs-neovim ruby-neovim

# APM (Agent Package Manager)
RUN curl -sSL https://aka.ms/apm-unix | sh -s -- --prefix /usr/local

# Environment Settings
RUN ln -sf /usr/share/zoneinfo/Asia/Tokyo /etc/localtime
