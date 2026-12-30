FROM node:24-slim AS build

WORKDIR /srv
ENV NEXT_TELEMETRY_DISABLED=1

COPY package.json package-lock.json ./
RUN npm ci

# The NEXT_PUBLIC_ values are put into the pages here, not when the container starts.
# They come from .env.production.
COPY . .
RUN BUILD_STANDALONE=1 npm run build

FROM node:24-slim

WORKDIR /srv
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1

COPY --from=build /srv/.next/standalone ./
COPY --from=build /srv/.next/static ./.next/static
COPY --from=build /srv/public ./public

# Lets this ordinary web server run on AWS Lambda. Outside Lambda it does nothing.
COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:1.1.0 /lambda-adapter /opt/extensions/lambda-adapter

USER node

# Lambda terminates HTTPS in front of the container.
CMD ["sh", "-c", "HOSTNAME=0.0.0.0 PORT=${PORT:-8080} exec node server.js"]
