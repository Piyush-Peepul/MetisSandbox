FROM piyushpeepul/metis:v1.0

WORKDIR /app

COPY package.json ./
RUN npm install --omit=dev

COPY server.js ./
COPY bindings/ ./bindings/
COPY examples/ ./examples/

ENV NODE_ENV=production

EXPOSE 10000

CMD ["node", "server.js"]
