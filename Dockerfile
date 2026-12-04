FROM flyway/flyway:13.2.0-alpine AS app

COPY --chown=flyway:flyway db/migrations /flyway/sql
COPY --chown=flyway:flyway db/flyway.conf /flyway/conf/flyway.conf

# Generate SBOM
FROM anchore/syft:v1.57.2 AS sbom-generator
COPY --from=app / /scanroot
ENV SYFT_FILE_METADATA_SELECTION=none
RUN ["/syft", "scan", "dir:/scanroot", "--override-default-catalogers", "image", "-o", "cyclonedx-json=/bom.json"]

# Copy SBOM
FROM app
ARG GITHUB_SHA
COPY --from=sbom-generator /bom.json /sbom/${GITHUB_SHA}.json
