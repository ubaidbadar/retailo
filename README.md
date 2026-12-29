# Store app

One store's counter, stock, purchases, khata and cash book. Made from Restora: the same sign-in, roles, shared counters, customers, khata, offline work, printing and Windows app. What was a dish is now a product with stock, and an order is now a bill.

| Folder | What it is |
| --- | --- |
| `backend` | The server: Bun, Hono, MongoDB |
| `web` | The app people use, on phone and computer: React, installable, works without internet |
| `pc` | The Windows app: the same `web` inside, printing straight to Windows printers |

Keep all three in one GitHub repository. `pc` builds from `web`, so a change there reaches both.

## Try it on your computer

You need Bun 1.4.3, Node 24 and MongoDB 8 (or Docker for MongoDB).

```bash
# MongoDB must run as a replica set, even alone: a bill, its stock and its khata are saved together or not at all.
docker run -d --name store-mongo -p 27017:27017 mongo:8 --replSet rs0 --bind_ip_all
docker exec store-mongo mongosh --quiet --eval "rs.initiate({_id:'rs0',members:[{_id:0,host:'localhost:27017'}]})"

cd backend && bun install && cp .env.example .env   # NODE_ENV=development, PORT=5001, both addresses http://localhost:3000, WEB_DIR empty
bun run dev

cd web && corepack enable && yarn install && cp .env.example .env && yarn dev   # http://localhost:3000
```

`BETTER_AUTH_SECRET` and `SETUP_CODE` in `backend/.env` need a value.

## Put it online

One small Linux server (2 GB memory) with Docker, and a domain pointing at it:

```bash
cp .env.example .env      # the domain, a long random secret, and a setup code of your choice
docker compose up -d --build
```

Open the domain, choose **Create an account** and type the setup code. That account is the owner. Nobody else can sign up without an invitation from Settings › Staff.

Photos and the logo are kept on the server. To keep them on Cloudflare R2, fill in the `R2_` settings.

**Email is optional.** Without it, copy the invitation link and send it yourself; a password reset code is printed in the server's log (`docker compose logs app`). With the `SMTP_` settings both are emailed. Every setting is explained in `backend/.env.example`.

**Back up every night**, and keep the copy on another machine:

```bash
docker compose exec -T mongo mongodump --archive --gzip --db store > store-$(date +%F).gz
```

## The Windows app

1. Put the store's address and name in `pc/store.config.json`.
2. On GitHub: Actions › **Windows app** › Run workflow. Download the installer from the finished run.

On a Windows computer with Node 24 and Rust: `yarn install` in `web`, then `npm run build` in `pc`.

The installer is not signed, so Windows asks before the first start. Choose the receipt printer in Settings › Printing. Phones and other computers can then print on it too, while the app is open there.

## WhatsApp

Sending a receipt, a khata reminder or an invitation opens your own WhatsApp and needs no setup.

Reading and answering customers inside the app (`/whatsapp`) needs a Meta app with WhatsApp Cloud API and Embedded Signup. Fill in the `WHATSAPP_` settings, set Meta's webhook to `https://<domain>/api/v1/webhooks/whatsapp`, then open `/settings/whatsapp`. These two pages are not in the menu.

## How money and stock work

- A line is charged in whole rupees. Prices may have paisa (Rs 62.50 a foot).
- Goods sold by length, weight or volume can have parts (2.5 ft); pieces cannot.
- A bill is finished when it is saved: paid, or on khata with an optional part paid now. It is not edited. A mistake is cancelled the same day; goods that come back later are a return, which counts on the day it happens.
- A return gives back its share of what was charged, so a discount is shared too. Damaged goods are not put back in stock.
- A product's cost is the average of what is on the shelf. Discount and carriage on a purchase are spread over its goods.
- Stock may go below zero: a sale is never refused because the count was wrong. Count the shelf to correct it.
- Cost and profit are shown only to roles with “See cost prices and profit”.
- Without internet the app keeps selling and sends the bills later, at the prices the customer was told. Returns, cancelling, purchases and payments need the internet.

## For developers

```bash
cd backend && bun run check     # types and tests, on a real MongoDB it downloads
cd web && yarn verify           # types, lint, tests and build
cd pc && npm run ui && npm test # the Windows side
```

- The code keeps Restora's names: `Order` is a bill, `MenuItem` a product, `restaurant` the store. Only what people read was changed.
- `shared/` is the same in `backend` and `web`. Change both.
- One installation is one store. The branch and restaurant ids stay in the data, so a second shop can be added later.
