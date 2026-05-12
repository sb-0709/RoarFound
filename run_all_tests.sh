#!/bin/bash

# RoarFound Combined Test Runner Script with Separate Coverage Reports
echo "🧪 Running RoarFound Complete Test Suite with Separate Coverage"
echo "=============================================================="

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

# Check if test frameworks are available
if ! bundle exec rspec --version &> /dev/null; then
    print_error "RSpec is not available. Please run 'bundle install' first."
    exit 1
fi

if ! bundle exec cucumber --version &> /dev/null; then
    print_error "Cucumber is not available. Please run 'bundle install' first."
    exit 1
fi

print_status "Starting complete test suite with separate coverage analysis..."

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

echo ""
echo "=========================================="
echo "🧪 STEP 1: Running RSpec Unit Tests"
echo "=========================================="
echo ""

# Run RSpec tests with detailed output and coverage
bundle exec rspec --format documentation --color

# Capture RSpec exit code
RSPEC_EXIT_CODE=$?

echo ""
echo "=========================================="
echo "🧪 STEP 2: Running Cucumber Integration Tests"
echo "=========================================="
echo ""

# Run Cucumber tests with pretty output (will merge with RSpec coverage)
bundle exec cucumber --format pretty --color

# Capture Cucumber exit code
CUCUMBER_EXIT_CODE=$?

echo ""
echo "=========================================="
echo "📊 COMBINED TEST RESULTS"
echo "=========================================="
echo ""

# Check if separate coverage reports were generated
RSPEC_COV_EXISTS=false
CUCUMBER_COV_EXISTS=false

if [ -d "coverage/rspec" ]; then
    RSPEC_COV_EXISTS=true
fi

if [ -d "coverage/cucumber" ]; then
    CUCUMBER_COV_EXISTS=true
fi

if [ "$RSPEC_COV_EXISTS" = true ] || [ "$CUCUMBER_COV_EXISTS" = true ]; then
    print_success "Separate coverage reports generated successfully!"
    echo ""
    echo "📊 Coverage Reports (Generated Separately):"
    
    if [ "$RSPEC_COV_EXISTS" = true ]; then
        echo "   ✓ RSpec Coverage: coverage/rspec/index.html"
        echo "     - Shows ONLY RSpec unit test coverage"
    else
        echo "   ✗ RSpec Coverage: Not generated"
    fi
    
    if [ "$CUCUMBER_COV_EXISTS" = true ]; then
        echo "   ✓ Cucumber Coverage: coverage/cucumber/index.html"
        echo "     - Shows ONLY Cucumber integration test coverage"
    else
        echo "   ✗ Cucumber Coverage: Not generated"
    fi
    
    echo ""
    print_status "Important: Coverage reports are now SEPARATE:"
    echo "   - Each report shows coverage for its test suite ONLY"
    echo "   - This prevents misleading combined coverage percentages"
    echo "   - View each report separately to see true coverage per suite"
else
    print_warning "Coverage reports not generated. Make sure SimpleCov is properly configured."
fi

echo ""

# Report test results
if [ $RSPEC_EXIT_CODE -eq 0 ] && [ $CUCUMBER_EXIT_CODE -eq 0 ]; then
    print_success "All tests passed! ✅"
    echo ""
    echo "📊 Test Summary:"
    echo "   ✓ RSpec Unit Tests: PASSED"
    echo "   ✓ Cucumber Integration Tests: PASSED"
    echo "   ✓ Separate Coverage: ANALYZED"
    TEST_EXIT_CODE=0
elif [ $RSPEC_EXIT_CODE -ne 0 ] && [ $CUCUMBER_EXIT_CODE -ne 0 ]; then
    print_error "Both test suites failed! ❌"
    echo ""
    echo "📊 Test Summary:"
    echo "   ✗ RSpec Unit Tests: FAILED"
    echo "   ✗ Cucumber Integration Tests: FAILED"
    echo "   - Check the output above for details"
    TEST_EXIT_CODE=1
elif [ $RSPEC_EXIT_CODE -ne 0 ]; then
    print_error "RSpec tests failed! ❌"
    echo ""
    echo "📊 Test Summary:"
    echo "   ✗ RSpec Unit Tests: FAILED"
    echo "   ✓ Cucumber Integration Tests: PASSED"
    echo "   - Check the RSpec output above for details"
    TEST_EXIT_CODE=1
else
    print_error "Cucumber tests failed! ❌"
    echo ""
    echo "📊 Test Summary:"
    echo "   ✓ RSpec Unit Tests: PASSED"
    echo "   ✗ Cucumber Integration Tests: FAILED"
    echo "   - Check the Cucumber output above for details"
    TEST_EXIT_CODE=1
fi

echo ""
echo "🔧 Test Commands:"
echo "   - Run all tests: ./run_all_tests.sh"
echo "   - Run RSpec only: ./run_rspec_tests.sh"
echo "   - Run Cucumber only: ./run_cucumber_tests.sh"
echo "   - View RSpec coverage: open coverage/rspec/index.html"
echo "   - View Cucumber coverage: open coverage/cucumber/index.html"

exit $TEST_EXIT_CODE
