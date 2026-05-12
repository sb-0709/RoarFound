#!/bin/bash

# RoarFound Cucumber Test Runner Script with Coverage
echo "🧪 Running RoarFound Cucumber Tests with Coverage"
echo "==============================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check if we're in the right directory
if [ ! -f "Gemfile" ]; then
    print_error "Gemfile not found. Please run this script from the RoarFound project root directory."
    exit 1
fi

# Check if Cucumber is available
if ! bundle exec cucumber --version &> /dev/null; then
    print_error "Cucumber is not available. Please run 'bundle install' first."
    exit 1
fi

print_status "Starting Cucumber test suite with coverage analysis..."

# Set test environment and enable coverage
export RAILS_ENV=test
export COVERAGE=true

# Clean previous coverage reports
if [ -d "coverage" ]; then
    print_status "Cleaning previous coverage reports..."
    rm -rf coverage
fi

# Prepare test database
print_status "Preparing test database..."
bundle exec rails db:test:prepare

if [ $? -eq 0 ]; then
    print_success "Test database prepared successfully."
else
    print_error "Failed to prepare test database."
    exit 1
fi

# Run Cucumber tests with pretty output and coverage
print_status "Running Cucumber integration tests with coverage analysis..."
echo ""

bundle exec cucumber --format pretty --color

# Capture exit code
CUCUMBER_EXIT_CODE=$?

echo ""
echo "=========================================="

# Check if coverage report was generated
if [ -d "coverage/cucumber" ]; then
    print_success "Cucumber coverage report generated successfully!"
    echo ""
    echo "📊 Cucumber Coverage Report:"
    echo "   - HTML Report: coverage/cucumber/index.html"
    echo "   - Text Report: coverage/cucumber/.resultset.json"
    echo ""
    
    # Display coverage summary if available
    if [ -f "coverage/cucumber/index.html" ]; then
        print_status "Cucumber Coverage Summary:"
        echo "   - Open coverage/cucumber/index.html in your browser for detailed coverage report"
        echo "   - This shows ONLY Cucumber integration test coverage"
        echo "   - Coverage threshold: 80% overall, 70% per file"
        echo "   - Cucumber coverage analysis complete"
    fi
else
    print_warning "Cucumber coverage report not generated. Make sure SimpleCov is properly configured."
fi

if [ $CUCUMBER_EXIT_CODE -eq 0 ]; then
    print_success "All Cucumber tests passed! ✅"
    echo ""
    echo "📊 Test Summary:"
    echo "   - Integration tests: PASSED"
    echo "   - User registration: PASSED"
    echo "   - Item management: PASSED"
    echo "   - Smart matching: PASSED"
    echo "   - Dashboard functionality: PASSED"
    echo "   - Coverage: ANALYZED"
else
    print_error "Some Cucumber tests failed! ❌"
    echo ""
    echo "📊 Test Summary:"
    echo "   - Integration tests: FAILED"
    echo "   - Check the output above for details"
    echo "   - Fix failing tests before proceeding"
fi

echo ""
echo "🔧 Cucumber Test Commands:"
echo "   - Run all tests: ./run_cucumber_tests.sh"
echo "   - Run specific feature: bundle exec cucumber features/user_registration.feature"
echo "   - Run with tags: bundle exec cucumber --tags @smoke"
echo "   - Dry run: bundle exec cucumber --dry-run"
echo "   - View Cucumber coverage: open coverage/cucumber/index.html"

exit $CUCUMBER_EXIT_CODE
