# A stand-in for a fresh Digital Ocean droplet: Ubuntu 24.04 plus the packages
# the droplet image already ships, and a sudo user as created in the README.
FROM ubuntu:24.04

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ubuntu-minimal sudo git curl ca-certificates openssh-server nano vim-tiny locales \
 && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash --groups sudo brian \
 && echo 'brian ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/brian

USER brian
WORKDIR /home/brian/cloud-config
COPY --chown=brian:brian . .

CMD ["./test/in-container.sh"]
