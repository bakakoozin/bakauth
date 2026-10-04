FROM ghcr.io/zitadel/zitadel:v4.17.0

EXPOSE 8080

CMD ["start-from-init", "--masterkeyFromEnv", "--tlsMode", "external"]
