FROM public.ecr.aws/o5x5t0j3/amd64/api_development:integration_test_anveshak-generic

ARG ANVESHAK_BRANCH

## install Anveshak
RUN mkdir anveshak && curl -sL https://github.com/anveshak/anveshak/tarball/${ANVESHAK_BRANCH} | tar zx --strip-components=1 -C anveshak
ADD base/agent/preloaded-vars.conf /anveshak/etc/preloaded-vars.conf
RUN /anveshak/install.sh

COPY base/agent/entrypoint.sh /scripts/entrypoint.sh

HEALTHCHECK --retries=900 --interval=1s --timeout=40s --start-period=30s CMD /usr/bin/python3 /tmp_volume/healthcheck/healthcheck.py || exit 1
