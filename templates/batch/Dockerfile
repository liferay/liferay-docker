FROM liferay/base:latest

ARG LABEL_BUILD_DATE
ARG LABEL_NAME
ARG LABEL_VCS_REF
ARG LABEL_VCS_URL
ARG LABEL_VERSION

COPY resources/ /

ENTRYPOINT ["tini", "-v", "--", "/usr/local/bin/liferay_batch_entrypoint.sh"]

ENV LANG="C.UTF-8"
ENV LIFERAY_BATCH_CURL_OPTIONS=
ENV LIFERAY_BATCH_DIR=/opt/liferay/batch
ENV LIFERAY_BATCH_MAX_WAIT_SECONDS=540
ENV LIFERAY_BATCH_OAUTH_APP_ERC=
ENV LIFERAY_BATCH_SITE_INITIALIZER_DIR=/opt/liferay/site-initializer
ENV LIFERAY_BATCH_STRUCTURED_LOGGING_ENABLED=false

LABEL org.label-schema.build-date="${LABEL_BUILD_DATE}"
LABEL org.label-schema.name="${LABEL_NAME}"
LABEL org.label-schema.schema-version="1.0"
LABEL org.label-schema.vcs-ref="${LABEL_VCS_REF}"
LABEL org.label-schema.vcs-url="${LABEL_VCS_URL}"
LABEL org.label-schema.vendor="Liferay, Inc."
LABEL org.label-schema.version="${LABEL_VERSION}"

RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive TZ=Etc/UTC apt-get install --no-install-recommends --yes openssl && \
	apt-get clean

USER liferay:liferay

WORKDIR /opt/liferay