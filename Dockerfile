FROM ghcr.io/zitadel/zitadel:v4.16.2

EXPOSE 8080

CMD ["start-from-init", "--masterkeyFromEnv", "--tlsMode", "external"]
