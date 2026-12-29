# Heba Al-Qadasi · Developer Portfolio

**[GitHub](https://github.com/hebaalqadasi) · [LinkedIn](https://www.linkedin.com/in/heba-al-qadasi/)**

I built this bilingual portfolio so I could publish a project, replace my CV, or update a certificate from one dashboard. Visitors can explore my work in English or Arabic and send a message directly to my dashboard inbox.

## From draft to published project

1. **Compose** — Write the project summary in both languages, select technologies from the skills catalog, and upload a cover and gallery.
2. **Preview** — Check the project card in the editor before publishing.
3. **Publish** — The public page shows published projects and filters out hidden skills and categories. Archiving a project removes it from the public selection.
4. **Maintain** — Restore deleted projects from the trash or update their details as the work evolves.

## Visitor experience

- Switch between English and Arabic with right-to-left support and a fallback when a translation is missing.
- Browse project and certificate cards by touch or keyboard. Open project details and inspect screenshots.
- Explore services and skills. The skills strip respects reduced-motion preferences and can be paused.
- Send a message with inline validation. If delivery cannot be confirmed, the form keeps the draft.

## Dashboard

| Area | Controls |
| --- | --- |
| Profile | Introduction, images, availability, social links and CV |
| Content | Services, skill categories, skills, education and experience |
| Certificates | Issuer, issue and expiry dates, verification links, images and PDFs |
| Inbox | Search, mark as read or unread, archive and restore |
| Settings | Account details, password and preferred portfolio language |

## Implementation

**Laravel 12 · PHP 8.2 · MySQL · Blade · CSS · JavaScript**

- `app/Services/PortfolioService.php` loads the configured owner and filters public content. Empty collections let the view skip sections that have nothing to show.
- `app/Services/PortfolioWebp.php` and `PortfolioFileService.php` handle image optimization and file storage. WebP copies reduce transfer size for project images.
- `public/assets/fonts/heba-v1/` serves Inter and Cairo locally, alongside their licenses.
- `app/Http/Controllers/PortfolioMessageController.php` validates submissions, limits attempts per IP and supports JSON and redirect responses.
- `routes/web.php` connects the public routes and groups protected dashboard features. Separate route files cover content, projects, messages and settings.

## Local setup

Use PHP 8.2 or a compatible PHP 8.x release, Composer 2, MySQL or MariaDB, and Node.js with npm for the Vite build. Enable PHP GD with WebP support for image optimization.

### 1. Prepare a fresh checkout

Run in PowerShell with access to the repository.

```powershell
git clone https://github.com/hebaalqadasi/heba-portfolio.git
Set-Location heba-portfolio
Copy-Item .env.example .env
composer install
php artisan key:generate
```

### 2. Configure storage and the database

Create an empty local database. Set the database connection, host, port, database name, username and password in `.env`. Set `APP_URL=http://127.0.0.1:8000`.

```powershell
php artisan migrate
php artisan storage:link
npm install
npm run build
```

### 3. Configure the owner before opening the site

The homepage looks up a user by `config('admin.user_id')`. An empty users table will cause a 404. Inspect the local account setup before running any seeder.

```powershell
Get-Content config/admin.php
Get-Content database/seeders/DatabaseSeeder.php
```

Provision a local user with a hashed password and set the configured owner ID to that user's ID. Check that the account passes the `access-admin` gate. Verify the owner lookup in Tinker.

```powershell
php artisan config:clear
php artisan tinker --execute="dump(App\Models\User::whereKey(config('admin.user_id'))->exists());"
```

Once the lookup returns `true`, start the server.

```powershell
php artisan serve
```

Open the [admin login](http://127.0.0.1:8000/admin/login), save the profile, and add content. Check the [public portfolio](http://127.0.0.1:8000/) in both languages.

> A fresh clone excludes the original database, private environment settings and dashboard uploads. To reproduce an existing installation, restore its database and corresponding files under `storage/app/public` from authorized backups.

## Checks

```powershell
composer check-platform-reqs
php artisan view:cache
node --check public/assets/js/portfolio/main.js
node --check public/assets/js/portfolio/showcase.js
node --check public/assets/js/portfolio/modals.js
```

For a functional check, publish a sample project, confirm it appears in both languages, then archive it and verify it disappears. Submit a test message and confirm it reaches the dashboard inbox.
