# RoarFound - Columbia's Lost & Found Platform

🔍 **Lost something? We'll find it.** Columbia University's trusted lost & found platform connecting students through smart matching and secure verification.

## Team
- Jasrine Kaur Dham (UNI: jd4122)
- ChunYao Hsieh (UNI: ch3884)
- Sanskriti Bansal (UNI: sb5215)
- Keshav Beriwal (UNI: kb3492)

## Project Links
- **Implementation details for each iteration:** https://docs.google.com/document/d/1qRsZjIsYpRCtc5jlWH4-vX3dm0WupHHM8I0vi-x4Bao/edit?tab=t.0
- **Heroku link for the project:** https://roar-found-be0e185f4c3c.herokuapp.com/
- **GitHub link (view code in main branch):** https://github.com/BrendonJYHsieh/RoarFound
- **Demo YouTube Link:** https://www.youtube.com/watch?v=zmXavtqR_eQ

## Project Iteration #3 (proj-launch) Details:

proj-launch enhancements mainly focused on improving our test coverage:

- Improved cucumber test coverage
- Implemented separate SimpleCov coverage reports for independent RSpec and Cucumber analysis (run `./run_all_tests.sh`)
- **Rspec coverage:** 96.4% (please run `./run_rspec_tests.sh` or `RAILS_ENV=test bundle exec rspec`)
- **Cucumber coverage:** 86.36% (please run `./run_cucumber_tests.sh` or `bundle exec cucumber`)

## Project Iteration #2 Details:

### User Stories Implemented (Cucumber)

| **Feature** | **Core Scenarios** | **Purpose / Outcome** |
|--------------|--------------------|------------------------|
| **Lost Item Management** | Post, view, close lost items; attach photos; answer verification prompts when required; validate bad inputs | Full lost-item lifecycle with media support and ownership controls |
| **Found Item Management** | Post and manage found items; attach photos; add verification questions (4-option MCQs); mark returned or closed; receive and respond to claims | Found-item lifecycle with verification, media, and claim workflows for finders |
| **Smart Matching through Suggestions** | Show potential suggestions for a posted lost item on the feed (top 20, >=30% score) | End-to-end matching: auto-find candidates, create matches on verification |
| **Verification System** | Founder creates MCQ verification questions (4 options); claimer submits claim (answers + description); pass if >50% correct; finder approves/rejects; description-mandatory fallback when no questions | Prevents false claims and automates match creation when verification succeeds; supports retries on failure |
| **Notifications (in-app & email)** | Notify users when potential matches appear, when a claim is made, and when a claim is approved/rejected | Keeps users informed of match/claim activity both in-app and via email |
| **Enhanced Search & Filters** | Search by campus location, date range, and keywords; apply filters on found/lost feeds by location, date, and type | Helps users quickly narrow results and find relevant items on feeds |
| **Photo Uploads** | Upload photos for lost/found items and profiles; Cloudinary-backed storage in production | Visual evidence improves match accuracy and trustworthiness |

**All scenarios pass** under Cucumber, confirming end-to-end user workflows function correctly (sign-up → posting → claiming → approve/deny claims → matching/verification flows).

### RSpec Unit Tests Implemented

**Note:** The test suite includes unit specs for newly added features (matching, verification, search, notifications, and photo uploads) in addition to core models.

| **Model / Component** | **What Was Tested** | **Why It's Important** |
|------------------------|--------------------|------------------------|
| **LostItem** | Field validations, associations, scopes/filters (`active`, `recent`, `by_type`, `by_location`), attachment handling (photos), methods (`mark_as_found!`, `close!`, verification question serialization), and status transitions. | Confirms the lost item lifecycle (posting → found/closed), media support, filters, and verification-related behavior. |
| **FoundItem** | Validations, scopes, attachment handling (photos), verification question storage, methods (`mark_as_returned!`, `close!`), and claim handling (claim creation/cancellation). | Verifies found item lifecycle, verification data model, and that returning items and claim changes affect reputation and matches. |
| **Smart Matching through Suggestions** | Similarity scoring logic, and match-finding jobs/services that compute relevance and rank (top-20, threshold filtering). | Ensures the matching algorithm produces expected scores, ranking, and that background jobs create candidate matches reliably. |
| **Verification logic (service/controller)** | Scoring of verification answers, >50% pass threshold behavior, description fallback when no questions, retry behavior for failed attempts. | Prevents false claims and verifies automatic match creation when verification succeeds, match lifecycle actions (`claim!`, `approve!`, `reject!`) | 
| **Notification** | Creation of notifications (in-app), mailer delivery stubs/flows for claim and match emails, unread filtering, and marking-as-read behavior. | Ensures users are notified (in-app and email) when matches or claims occur and notifications surface correctly. |
| **Search & Filters** | Controller/request specs and model scope tests for searching by location, date range, keywords, and feed filters for type/location/date. | Validates that search and filtering produce correct result sets used by feeds. |
| **Photo Uploads (Active Storage)** | Attachment specs for lost/found/profile images, validations on content type/size, and integration tests simulating uploads (Cloudinary in production). | Confirms media uploads attach correctly and are validated; helps prevent invalid or large uploads. |

📊 **Test Coverage (Iteration 2)**  
- **RSpec:** ~96.4% (models and methods fully covered, `./run_rspec_tests.sh`)  
- **Cucumber:** ~75% (end-to-end user flows tested, `./run_cucumber_tests.sh`)  
- **Combined (SimpleCov):** ~97% overall  (`./run_all_tests.sh`)

✅ These RSpec tests, together with Cucumber stories, verify that all key workflows — from user registration to claiming and approving items — function correctly across the app.

**Note on Test Coverage**

Cucumber coverage appears at **~75%** because it focuses on user-level workflows (UI and end-to-end features) implemented in **Iteration 1 and 2**, such as registration, profile management, lost/found item flows, matching algorithm, enhanced search, verification and notification system.  
Some backend logic, helper methods, and model behaviors aren't directly testable through the UI — those are fully covered in **RSpec (~96.4%)**.  
The codebase includes features like image uploads, in-app notifications, and smart matching that are fully implemented and tested.

## Project Iteration #1 (MVP) Details:

- **Demonstration link**: https://drive.google.com/file/d/10OuZcvoiv7eiaz0vwCZytVbI-XFxYz8G/view?usp=sharing

### User Stories Implemented (Cucumber)

| **Feature** | **Core Scenarios** | **Purpose / Outcome** |
|--------------|--------------------|------------------------|
| **User Registration & Login** | Register with valid `.edu` email, log in, handle invalid credentials | Enables secure authentication and access control with Columbia email validation |
| **User Profile Management** | View and edit profile, track profile completion, view reputation score | Allows students to manage personal info and build trust through reputation system |
| **Lost Item Management** | Post, view, close, and mark lost items as found; validate bad inputs | Implements full CRUD flow for lost items, including feed and ownership restrictions |
| **Found Item Management** | Post and manage found items; mark returned or closed; claim items found by others on found items feed | Covers found-item lifecycle, reputation rewards, and claiming mechanism |
| **Matching & Claim Lifecycle** | Claimer requests an item, finder approves/denies match, status updates for both the finder and claimer | Simulates the complete lost-found matching and approval workflow across users |

**All scenarios pass** under Cucumber, confirming end-to-end user workflows function correctly (sign-up → posting → claiming → approve/deny claims).

### RSpec Unit Tests Implemented

**Note:** Some of the functionality tested under RSpec (eg similarity scores, notifications, filtering by location etc.) will be a part of Iteration 2.

| **Model / Component** | **What Was Tested** | **Why It's Important** |
|------------------------|--------------------|------------------------|
| **User** | Validations for Columbia `.edu` email, UNI format, password, and phone. Associations with lost/found items. Methods for reputation, trust level, and profile completion. | Ensures only valid Columbia users can sign up, reputation and trust scores update correctly, and profile features work as intended. |
| **LostItem** | Field validations, associations, filters (`active`, `recent`, `by_type`, `by_location`), methods (`mark_as_found!`, `close!`, verification questions), and status transitions. | Confirms the lost item lifecycle (posting → found/closed) and verifies filters, status changes, and question serialization. |
| **FoundItem** | Similar to LostItem: validations, filters, and methods (`mark_as_returned!`, `close!`). Tests that returning an item updates user reputation and cancels matches. | Verifies the found item lifecycle and that returning items properly increases reputation and updates related matches. |
| **Match** | Validations for similarity score and status, lifecycle actions (`claim!`, `approve!`, `reject!`), and notifications on approval/rejection. | Ensures claiming and approving items update statuses correctly and trigger notifications for users. |
| **Notification** | Associations (user + polymorphic link), unread filtering, marking as read, and default values. | Makes sure users get proper notifications when item statuses change and that read/unread behavior works correctly. |

📊 **Test Coverage (Iteration 1)**  
- **RSpec:** ~96% (models and methods fully covered, `./run_rspec_tests.sh`)  
- **Cucumber:** ~62% (end-to-end user flows tested, `./run_cucumber_tests.sh`)  
- **Combined (SimpleCov):** ~96% overall  (`./run_all_tests.sh`)

✅ These RSpec tests, together with Cucumber stories, verify that all key workflows — from user registration to claiming and approving items — function correctly across the app.

**Note on Test Coverage**

Cucumber coverage appears low at **~62%** because it focuses on user-level workflows (UI and end-to-end features) implemented in **Iteration 1**, such as registration, profile management, and lost/found item flows.  
Some backend logic, helper methods, and model behaviors aren't directly testable through the UI — those are fully covered in **RSpec (~96%)**.  

## Features

- **Columbia Integration**: .edu email validation and campus-specific locations
- **Reputation System**: Build trust within the community
- **Mobile-Friendly**: Responsive design for on-the-go usage
- **Real-time Dashboard**: View your items, matches, and notifications in one place
- **Image Uploads**: Upload photos for lost items, found items, and profile pictures (Cloudinary integration)
- **In-App Notifications**: Real-time notifications for matches, claims, and status updates
- **Smart Matching**: Automatic matching based on item type, location, date, and description
- **Secure Verification**: Question-based authentication prevents false claims
- **Enhanced search**: Search by type, location and date range. Sort by newest or oldest

## Prerequisites

### For Local Development
- Ruby 3.3.4
- Rails 8.0.3
- SQLite3 (development/test) or PostgreSQL 12+ (production)
- Bundler gem

### For Heroku Deployment
- Heroku CLI
- Git
- Heroku account
- Cloudinary account (for image uploads)

## Local Development Setup

### Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/RoarFound.git
   cd RoarFound
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Setup database**
   ```bash
   rails db:create db:migrate db:seed
   ```

4. **Start the server**
   ```bash
   rails server
   ```
   Or use the provided script:
   ```bash
   ./start_server.sh
   ```

5. **Access the application**
   Open your browser to `http://localhost:3000`

### Alternative: Automated Installation

For a fully automated setup (including PostgreSQL installation):
```bash
./install.sh
```

This script will automatically:
- Check system requirements
- Install PostgreSQL if needed (optional, can use SQLite locally)
- Install Ruby dependencies
- Set up separate development and test databases
- Run migrations and seed data
- Create test scripts (run_rspec_tests.sh, run_cucumber_tests.sh)
- Create server startup script (start_server.sh)
- Configure test coverage reporting

## Database Management

### Cleanup Database
If you need to reset your databases:
```bash
./cleanup_postgres.sh
```

This script provides options to:
- Drop and recreate databases (nuclear option)
- Drop databases only
- Recreate databases only
- Reset development database only

### Database Information
- **Local Development**: SQLite3 (stored in `db/development.sqlite3`)
- **Local Testing**: SQLite3 (stored in `db/test.sqlite3`)
- **Production (Heroku)**: PostgreSQL

## Deployment to Heroku

### Heroku link for the project

https://roar-found-be0e185f4c3c.herokuapp.com/

### First Time Deployment

1. **Login to Heroku**
   ```bash
   heroku login
   ```

2. **Create Heroku app** (if not already created)
   ```bash
   heroku create
   ```

3. **Add PostgreSQL addon**
   ```bash
   heroku addons:create heroku-postgresql:essential-0
   ```

4. **Add Cloudinary for image uploads** (optional but recommended)
   ```bash
   # Get your Cloudinary URL from https://cloudinary.com
   heroku config:set CLOUDINARY_URL=cloudinary://your_api_key:your_api_secret@your_cloud_name
   ```
   See [CLOUDINARY_SETUP.md](CLOUDINARY_SETUP.md) for detailed instructions.

5. **Deploy to Heroku**
   ```bash
   git push heroku main
   ```

7. **Run database migrations**
   ```bash
   heroku run rails db:migrate
   ```

8. **Seed initial data** (optional)
   ```bash
   heroku run rails db:seed
   ```

9. **Open your app**
   ```bash
   heroku open
   ```

### Updating Deployed Application

After making changes and committing them:
```bash
git push heroku main
```

If you added new migrations:
```bash
heroku run rails db:migrate
```

### Heroku Management

```bash
# View logs
heroku logs --tail

# Open Rails console
heroku run rails console

# Check app status
heroku ps

# Restart app
heroku restart

# View environment variables
heroku config

# Set environment variable
heroku config:set KEY=value
```

### Heroku Addons Configuration

#### Image Uploads (Cloudinary)

✅ **Photo Uploads**: Enabled on Heroku using Cloudinary cloud storage.

To set up Cloudinary:
1. Create a free account at [https://cloudinary.com](https://cloudinary.com)
2. Get your `CLOUDINARY_URL` from the dashboard
3. Set it as an environment variable:
   ```bash
   heroku config:set CLOUDINARY_URL=cloudinary://your_api_key:your_api_secret@your_cloud_name
   ```

See [CLOUDINARY_SETUP.md](CLOUDINARY_SETUP.md) for detailed setup instructions.

**Note**: All features (user authentication, item posting, matching, dashboard, image uploads, in-app notifications) work fully on Heroku.


## Usage

### Getting Started
1. **Sign Up**: Create account with Columbia email (e.g., ab1234@columbia.edu)
2. **Upload Profile Photo**: Add a profile picture to help others recognize you
3. **Post Lost Item**: Report lost item with description, location, date, and photos
4. **Post Found Item**: Report found item with description, location, date, and photos
5. **View Dashboard**: Check your personalized dashboard for:
   - Your posted lost items
   - Your posted found items
   - Statistics and recent activity
   - Notifications and matches
6. **Browse Items**: View all active lost and found items from other users using the "Found Items Feed" and "Lost Items Feed"
7. **Get Notified**: Receive in-app notifications when:
   - Potential matches are found for your lost items
   - Someone claims your found item
   - Your claim is approved or rejected
8. **Coordinate Return**: Use contact information to arrange safe meetup locations

### Detailed Workflow

#### Posting a Found Item (with verification)

1. Go to "Post Found Item" and fill in item details: title, description, location, date found, and attach photos.
2. Optionally add one or more verification questions: each question supports 4 multiple-choice options; select the correct option for each question.
3. Submit the found item. The item appears in the Found Items feed and will be considered by the smart suggestions algorithm for potential lost-item matches.

#### Claiming a Found Item (verification flow)

1. On a found item's detail page, click "Claim" and provide the requested product description.
2. If the founder added verification questions, answer the multiple-choice questions (4 options each) and submit.
3. Verification evaluation:
   - If verification questions exist: your answers are scored. Scoring >50% creates a match automatically.
   - If no verification questions were provided: providing a product description is mandatory and creates a match automatically.
   - We make the description question mandatory in both the cases as it would allow the founder to evaluate the answers in the case when the two scores tie, and eventually identify the legitimate claimer.
4. After a successful verification/match the claimer will see the item labelled "already claimed" on feeds and cannot claim it again. If verification fails, the claimer may retry and the "Claim" button remains available until verification succeeds.
5. The founder can review the claimer's answers and description and then approve or reject the claim from their dashboard. Approving completes the return flow and updates reputation where applicable.

#### Finding Potential Matches (for a lost item)

1. Open a lost item's detail page and click "Show potential matches".
2. The smart suggestions algorithm runs and displays up to the top 20 candidate found-items that meet the minimum match threshold (30% by default).
3. Candidates are ordered by match score; click any candidate to view the found-item details and claim if appropriate.

#### Notifications & Email

- Users receive in-app notifications when potential matches are found for their lost items, when someone claims their found item, and when claims are approved/rejected.
- Email notifications are sent for key events (potential match found, claim submitted, claim approved/rejected). Email content may be stubbed in development and fully delivered in production depending on environment settings.

#### Searching & Filtering Feeds

- Apply filters to narrow results by campus location (e.g., Butler Library, Dodge), date range, and item type (phone, laptop, ID, etc.).
- Use the sort feature to sort the results based on newest and oldest postings.
- Combined filters, sort and keyword search are supported to quickly locate relevant items.

#### Photo Uploads

- Attach photos when creating lost or found items and when updating profile photos. Supported image types: JPG/PNG; size limits and validations are enforced by Active Storage (and Cloudinary in production).
- In production, images are uploaded through Cloudinary (set `CLOUDINARY_URL` in env). In development/test they are stored locally via Active Storage.

#### Dashboard (finder & claimer actions)

- Finder (found-item poster): view incoming claims, inspect claimer-provided descriptions and answers, approve or reject claims, mark items as returned/closed and reputation score changes after approval.
- Claimer: submit claims, retry verification if failed, view match status.


### User Registration
- **Email**: Must be valid Columbia .edu email
- **UNI**: University Network ID (format: ab1234)
- **Password**: Secure password with confirmation

### Supported Item Types
Phone, Laptop, Textbook, ID, Keys, Wallet, Backpack, Other

### Campus Locations
Butler Library, Lerner Hall, Hamilton Hall, John Jay Hall, and more...

## Testing

RoarFound includes comprehensive test coverage with both unit tests (RSpec) and integration tests (Cucumber). The project provides scripts for running tests individually or combined with merged coverage reports.

### Quick Test Commands

```bash
# Run all tests with combined coverage (recommended)
./run_all_tests.sh

# Run RSpec unit tests only (independent coverage)
./run_rspec_tests.sh

# Run Cucumber integration tests only (independent coverage)
./run_cucumber_tests.sh
```

### Combined Coverage Report

The `run_all_tests.sh` script provides merged coverage analysis from both test suites:
- Runs RSpec unit tests first
- Runs Cucumber integration tests second
- Merges coverage data from both suites
- Shows which code is covered by RSpec, Cucumber, or both
- Generates a single unified HTML report

This gives you a complete picture of your test coverage across all test types.

### RSpec Unit Tests
```bash
# Run all RSpec tests
./run_rspec_tests.sh

# Run specific test files
bundle exec rspec spec/models/user_spec.rb
bundle exec rspec spec/jobs/find_matches_job_spec.rb

# Run with detailed output
bundle exec rspec --format documentation

# Run specific test by line number
bundle exec rspec spec/models/user_spec.rb:25
```

### Cucumber Integration Tests
```bash
# Run all Cucumber tests
./run_cucumber_tests.sh

# Run specific features
bundle exec cucumber features/user_registration.feature
bundle exec cucumber features/smart_matching.feature

# Run with tags
bundle exec cucumber --tags @smoke

# Dry run (check syntax without executing)
bundle exec cucumber --dry-run
```

### Test Coverage

RoarFound uses SimpleCov for comprehensive test coverage analysis.

#### Coverage Analysis Options

**Combined Coverage (Recommended)**
```bash
# Run all tests with merged coverage
./run_all_tests.sh

# View the combined coverage report
open coverage/index.html
```

This approach runs both RSpec and Cucumber within the same SimpleCov session, producing a single merged report that shows:
- Overall coverage from both test suites
- Which lines are tested by RSpec, Cucumber, or both
- Complete coverage analysis across all test types

**Individual Coverage**
```bash
# Run RSpec only (generates RSpec-only coverage)
./run_rspec_tests.sh

# Run Cucumber only (generates Cucumber-only coverage)
./run_cucumber_tests.sh

# View coverage report
open coverage/index.html
```

**Note**: Individual test scripts generate independent coverage reports. Running one script will overwrite the previous coverage report. Use `./run_all_tests.sh` for accurate combined coverage analysis.

### Test Coverage Areas

- **Model Tests** (RSpec): Validations, associations, business logic
- **Controller Tests** (RSpec): Request handling and authentication
- **Job Tests** (RSpec): Background processing and matching algorithms
- **Integration Tests** (Cucumber): End-to-end user workflows
- **System Tests** (Cucumber): User registration, item management, matching

## Additional Details (For Development)

### Project Structure
```
app/
├── controllers/          # Application controllers
├── models/              # Data models and business logic
├── views/               # User interface templates
├── jobs/                # Background job processing
└── helpers/             # View helpers

spec/
├── models/              # Model unit tests
├── requests/            # Controller integration tests
├── jobs/                # Job processing tests
└── factories/           # Test data factories

features/                # Cucumber integration tests
├── step_definitions/    # Test step implementations
└── *.feature           # User story scenarios
```

### Key Models
- **User**: Columbia students with authentication, reputation system, and profile photos
- **LostItem**: Items reported as lost with verification questions and photos
- **FoundItem**: Items reported as found with verification questions and photos
- **Match**: Algorithm-generated matches with similarity scores
- **Notification**: User notifications for matches and updates (in-app only)

### Background Jobs

✅ **Background Jobs**: Enabled on Heroku using Solid Queue.

Background jobs handle:
- **Match Finding**: Automatically finding potential matches when items are posted
- **In-App Notifications**: Creating notifications asynchronously

For local development with background processing:
```bash
# Start the job processor
bundle exec solid_queue start
```

Or use the Procfile:
```bash
# Start both web and worker
foreman start
```

## Routes & Endpoints

### Authentication
- `GET /signup` - User registration page
- `POST /users` - Create new user account
- `GET /login` - Login page
- `POST /login` - Authenticate user
- `DELETE /logout` - End user session

### Dashboard
- `GET /dashboard` - User dashboard with statistics and recent items

### Lost Items
- `GET /lost_items` - List user's lost items
- `GET /lost_items/new` - New lost item form
- `POST /lost_items` - Create lost item
- `GET /lost_items/:id` - View specific lost item
- `PATCH /lost_items/:id` - Update lost item
- `DELETE /lost_items/:id` - Delete lost item
- `PATCH /lost_items/:id/mark_found` - Mark item as found
- `PATCH /lost_items/:id/close` - Close listing

### Found Items
- `GET /found_items` - List user's found items
- `GET /found_items/new` - New found item form
- `POST /found_items` - Create found item
- `GET /found_items/:id` - View specific found item
- `PATCH /found_items/:id` - Update found item
- `DELETE /found_items/:id` - Delete found item
- `PATCH /found_items/:id/mark_returned` - Mark item as returned
- `PATCH /found_items/:id/close` - Close listing

### Public Feeds
- `GET /lost_items/feed` - Public feed of all active lost items
- `GET /found_items/feed` - Public feed of all active found items

### Matches
- `GET /matches` - List user's matches
- `PATCH /matches/:id/verify` - Verify match ownership

### Notifications
- `GET /notifications` - View all notifications
- `PATCH /notifications/:id/read` - Mark notification as read

**In-App Notifications**: Users receive notifications for:
- Potential matches found for lost items
- Claims received on found items
- Claim approval/rejection status updates

## Technology Stack

### Backend
- **Framework**: Ruby on Rails 8.0.3
- **Language**: Ruby 3.3.4
- **Database**: SQLite3 (development/test), PostgreSQL (production)
- **Authentication**: Bcrypt for password hashing
- **Session Storage**: Rails session management
- **Image Storage**: Active Storage with Cloudinary (production)
- **Background Jobs**: Solid Queue for async processing

### Frontend
- **Views**: ERB templates
- **Styling**: Custom CSS with responsive design
- **JavaScript**: Vanilla JavaScript with Stimulus controllers
- **Icons**: Unicode emoji

### Testing
- **Unit Tests**: RSpec
- **Integration Tests**: Cucumber
- **Test Data**: FactoryBot
- **Coverage**: SimpleCov

### Deployment
- **Platform**: Heroku
- **Database**: Heroku PostgreSQL
- **Image Storage**: Cloudinary (cloud-based image storage)
- **Background Jobs**: Solid Queue (job processing)
- **Version Control**: Git

## Security Features

- **Email Validation**: Only Columbia .edu emails accepted
- **UNI Validation**: Proper University Network ID format required
- **Password Security**: Bcrypt hashing for password storage
- **Session Management**: Secure session handling with Rails
- **Privacy Protection**: Contact information visible only to logged-in users
- **CSRF Protection**: Rails built-in CSRF token protection
- **SQL Injection Prevention**: ActiveRecord parameterized queries

## Troubleshooting

### Common Issues

#### Local Development

**Issue**: `rails server` fails to start
```bash
# Solution: Ensure all dependencies are installed
bundle install
rails db:migrate
```

**Issue**: Database errors
```bash
# Solution: Reset the database
rails db:drop db:create db:migrate db:seed
```

**Issue**: Test failures
```bash
# Solution: Ensure test database is set up
RAILS_ENV=test rails db:create db:migrate
```

#### Heroku Deployment

**Issue**: Application error after deployment
```bash
# Check logs for details
heroku logs --tail

# Common solution: Run migrations
heroku run rails db:migrate
heroku restart
```

**Issue**: Photo upload errors
- **Cause**: Cloudinary not configured or invalid credentials
- **Solution**: 
  ```bash
  # Verify Cloudinary is set
  heroku config:get CLOUDINARY_URL
  
  # If missing, set it:
  heroku config:set CLOUDINARY_URL=cloudinary://your_api_key:your_api_secret@your_cloud_name
  ```
  See [CLOUDINARY_SETUP.md](CLOUDINARY_SETUP.md) for detailed instructions.

**Issue**: Database connection errors
```bash
# Check if PostgreSQL addon is active
heroku addons

# Restart the app
heroku restart
```

### Getting Help

If you encounter issues:
1. Check the logs: `heroku logs --tail` (production) or `rails server` output (local)
2. Review the error message carefully
3. Check if migrations are up to date: `heroku run rails db:migrate:status`
4. Verify environment is set up correctly: `heroku config`

## Quick Reference

### Most Common Commands

```bash
# Local Development
rails server                    # Start local server
rails console                   # Open Rails console
rails db:migrate               # Run pending migrations
rails db:seed                  # Seed database with initial data
rails db:reset                 # Drop, create, migrate, and seed
./install.sh                   # Fully automated setup
./start_server.sh              # Start the server

# Testing
./run_all_tests.sh              # Run both RSpec and cucumber tests (combined coverage)
./run_rspec_tests.sh          # Run RSpec unit tests with coverage
./run_cucumber_tests.sh       # Run Cucumber integration tests with coverage
open coverage/index.html       # View coverage report

# Heroku Production
git push heroku main           # Deploy to Heroku
heroku logs --tail             # View live logs
heroku run rails console       # Open production console
heroku run rails db:migrate    # Run migrations on Heroku
heroku restart                 # Restart application
heroku open                    # Open app in browser
heroku config                  # View environment variables
heroku addons                  # View installed addons

# Git Workflow
git status                     # Check status
git add .                      # Stage all changes
git commit -m "message"        # Commit changes
git push origin main           # Push to GitHub
git push heroku main           # Deploy to Heroku
```

## Additional Resources

### Setup Guides

- **[CLOUDINARY_SETUP.md](CLOUDINARY_SETUP.md)**: Detailed guide for setting up Cloudinary image storage

### Quick Setup Scripts

- **`./install.sh`**: Automated local development setup
- **`./start_server.sh`**: Quick server startup script

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

**Built with ❤️ for the Columbia University community**
