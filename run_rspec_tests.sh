#!/bin/bash

# RoarFound RSpec Test Runner Script with Coverage
echo "🧪 Running RoarFound RSpec Tests with Coverage"
echo "============================================="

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

# Check if RSpec is available
if ! bundle exec rspec --version &> /dev/null; then
    print_error "RSpec is not available. Please run 'bundle install' first."
    exit 1
fi

print_status "Starting RSpec test suite with coverage analysis..."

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

# Run RSpec tests with detailed output and coverage
print_status "Running RSpec unit tests with coverage analysis..."
echo ""

bundle exec rspec --format documentation --color

# Capture exit code
RSPEC_EXIT_CODE=$?

echo ""
echo "=========================================="

# Check if coverage report was generated
if [ -d "coverage/rspec" ]; then
    print_success "RSpec coverage report generated successfully!"
    echo ""
    echo "📊 RSpec Coverage Report:"
    echo "   - HTML Report: coverage/rspec/index.html"
    echo "   - Text Report: coverage/rspec/.resultset.json"
    echo ""
    
    # Display coverage summary if available
    if [ -f "coverage/rspec/index.html" ]; then
        print_status "RSpec Coverage Summary:"
        echo "   - Open coverage/rspec/index.html in your browser for detailed coverage report"
        echo "   - This shows ONLY RSpec unit test coverage"
        echo "   - Coverage threshold: 80% overall, 70% per file"
        echo "   - RSpec coverage analysis complete"
    fi
else
    print_warning "RSpec coverage report not generated. Make sure SimpleCov is properly configured."
fi

if [ $RSPEC_EXIT_CODE -eq 0 ]; then
    print_success "All RSpec tests passed! ✅"
    echo ""
    echo "📊 Test Summary:"
    echo "   - Unit tests: PASSED"
    echo "   - Model validations: PASSED"
    echo "   - Controller tests: PASSED"
    echo "   - Job tests: PASSED"
    echo "   - Helper tests: PASSED"
    echo "   - Coverage: ANALYZED"
else
    print_error "Some RSpec tests failed! ❌"
    echo ""
    echo "📊 Test Summary:"
    echo "   - Unit tests: FAILED"
    echo "   - Check the output above for details"
    echo "   - Fix failing tests before proceeding"
fi

echo ""
echo "🔧 RSpec Test Commands:"
echo "   - Run all tests: ./run_rspec_tests.sh"
echo "   - Run specific file: bundle exec rspec spec/models/user_spec.rb"
echo "   - Run with coverage: COVERAGE=true bundle exec rspec --format documentation"
echo "   - Run specific test: bundle exec rspec spec/models/user_spec.rb:25"
echo "   - View RSpec coverage: open coverage/rspec/index.html"

exit $RSPEC_EXIT_CODE
