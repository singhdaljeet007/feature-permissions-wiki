## Overview

This document explains the code coverage threshold system implemented in this project.
We've implemented a dynamic code coverage threshold system that allows different parts of the codebase to have their own specific coverage requirements, without needing separate Jest configuration files.

## How It Works

1. Coverage thresholds for different apps are defined in `coverage-thresholds.ts`
2. The Jest configuration in `jest.config.ts` reads these thresholds dynamically
3. When you run tests with coverage, the appropriate threshold is applied based on the `APP` environment variable

## Current Thresholds

The current thresholds for different parts of the codebase are:

| App/Module     | Lines | Statements | Functions | Branches |
| -------------- | ----- | ---------- | --------- | -------- |
| saas           | 80%   | 80%        | 70%       | 50%      |
| blade-platform | 75%   | 75%        | 65%       | 45%      |
| billing        | 70%   | 70%        | 60%       | 40%      |
| common         | 20%   | 20%        | 20%       | 15%      |
| default        | 0%    | 0%         | 0%        | 0%       |

## Running Tests with Coverage

To run tests with coverage for a specific app:

```bash
# For a specific app (e.g., saas)
yarn test:cov saas

# For common utilities
yarn test:cov:common

# Or using environment variable
APP=saas yarn test:cov
```

These commands will:

1. Generate appropriate SonarQube properties based on the app
2. Run tests with the correct coverage thresholds
3. Prepare coverage reports for SonarQube analysis

## All-in-One Test Script

We use a unified shell script `run-test-coverage.sh` that handles both test execution and SonarQube preparation:

```bash
# Run tests with coverage for a specific app
./run-test-coverage.sh saas

# Run tests with coverage for common module
./run-test-coverage.sh common

# Or through NPM scripts
yarn test:cov [app_name]

# Generate sonar properties only (without running tests)
./run-test-coverage.sh --sonar-only [app_name]
# Or with npm script
yarn sonar:prepare
```

## Customizing Thresholds

To modify the coverage thresholds for an app or add thresholds for a new app, edit the `coverage-thresholds.ts` file:

```typescript
// Define the threshold structure
export interface CoverageThreshold {
  lines: number
  statements: number
  functions: number
  branches: number
}

// Define the mapping of app names to thresholds
export interface ThresholdMap {
  [key: string]: CoverageThreshold
}

const thresholds: ThresholdMap = {
  // Default thresholds
  default: {
    lines: 0,
    statements: 0,
    functions: 0,
    branches: 0,
  },

  // App-specific thresholds
  saas: {
    lines: 80,
    statements: 80,
    functions: 70,
    branches: 50,
  },

  // Add your new app thresholds here
  'your-new-app': {
    lines: 75,
    statements: 75,
    functions: 65,
    branches: 45,
  },
}

export default thresholds
```

## SonarQube Integration

This project includes automatic SonarQube configuration that adapts to the specific app being tested:

1. When you run `yarn test:cov` or `yarn test:cov:common`, the appropriate SonarQube configuration is automatically generated
2. For the `common` module, it sets:
   - `sonar.sources=utils`
   - `sonar.tests=utils`
3. For all other apps, it sets:
   - `sonar.sources=src`
   - `sonar.tests=src`

You can also generate the SonarQube properties without running tests by using:

```bash
# Generate sonar properties for common module
yarn sonar:prepare common
# or
APP=common yarn sonar:prepare

# Generate sonar properties for a specific app
yarn sonar:prepare saas
# or
APP=saas yarn sonar:prepare
```

## Troubleshooting

If you encounter issues with the coverage thresholds:

1. Make sure the `APP` environment variable is correctly set
2. Check that your app name matches exactly what's defined in `coverage-thresholds.ts`
3. Verify that `jest.config.ts` is correctly loading the thresholds
4. Run tests with `--verbose` to see more detailed output
