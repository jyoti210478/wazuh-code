FROM ubuntu:18.04

RUN apt-get update && apt-get install -y curl apt-transport-https lsb-release gnupg2
RUN curl -s https://packages.anveshak.com/key/GPG-KEY-ANVESHAK | apt-key add - && \
    echo "deb https://packages.anveshak.com/3.x/apt/ stable main" | tee /etc/apt/sources.list.d/anveshak.list && \
    apt-get update && apt-get install anveshak-agent=3.13.2-1 -y
