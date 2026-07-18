FROM golang:1.26.5

COPY setup.sh /tmp/setup.sh
RUN chmod +x /tmp/setup.sh && /tmp/setup.sh && rm /tmp/setup.sh

ENV HOME=/home/claude
ENV PATH=/opt/claude/.local/bin:$PATH
ENV DISABLE_AUTOUPDATER=1

ENTRYPOINT ["claude"]
