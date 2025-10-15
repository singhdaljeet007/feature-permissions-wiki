# Standard Guidelines for writing unit test cases

## Jest Setup

* **Installation**: 
  [Jest](https://jestjs.io/), [@nestjs/testing](https://docs.nestjs.com/fundamentals/testing) and any necessary mocking libraries.

   ```js
      yarn install --save-dev jest @nestjs/testing

      yarn install --save-dev ts-jest @types/jest jest-sonar-reporter
   ```

   In case you're using `mongodb-memory-server` as well, make sure to use version 10.0.1 or later.
   ```js
      yarn install --save-dev mongodb-memory-server@^10.0.1
   ```
   *Please note that for lower versions the sonarqube pipeline might fail*

* **Configuration**: 
  Configure `jest.config.ts` file to define scope for code coverage(file path patterns to be covered), codeCoverageIgnorePatterns(Directories or files to be skipped), etc.

   ```js
      export default {
       collectCoverage: true,
       moduleFileExtensions: ['js', 'json', 'yaml', 'ts','md],
       roots: ['apps', 'libs'],
       testRegex: '.*\\.spec\\.ts$',
       transform: {
       '^.+\\.ts$': 'ts-jest',
     },
     coveragePathIgnorePatterns: [
      'dist',
      'node_modules',
      'coverage',
      'deployments',
      'docs',
     ],
     ...
     moduleNameMapper: pathsToModuleNameMapper(compilerOptions.paths),
     projects: ['<rootDir>/**/jest.config.js'],
     coverageReporters: [
       'json-summary',
       'lcov',
       'json',
       'html',
       'text',
       'lcov',
       'text-summary',
       ]
     }

   ``` 
   Add the following to your `.gitignore`
   ```
   test-report.xml
   ```

## Sonar Integration

   * **SonarQube Setup**:
       Ensure SonarQube or SonarCloud is configured in your CI pipeline for reporting.

   * **Sonar Scanner Configuration**: 

        Add `sonar-test-cases.properties` file with relevant configurations.

      ```js
         sonar.sources=src
         sonar.test.inclusions=**/*.spec.ts
         sonar.tests=src
         sonar.testExecutionReportPaths=test-report.xml
         sonar.javascript.lcov.reportPaths=coverage/lcov.info
         sonar.exclusions=dist/**,node_modules/**,coverage/**,deployments/**,docs/**,**/test/**,**/__tests__/**,**/__testData__/**,**/*.json,**/*.enum.ts,**/*.schema.ts,**/*.dto.ts,**/*.interface.ts,**/*.pipe.ts,**/*.validator.ts,**/*.constants.ts,**/*.error.ts,**/*.spec.ts
      ```

## Running unit tests

  * To run app specific unit tests, add the below command to the `package.json`
   ```js
      "test:cov": "jest --runInBand --coverage --no-cache $APP --forceExit --collectCoverageFrom=apps/$APP/**/*.ts --testResultsProcessor=jest-sonar-reporter",
   ``` 
      Use below command to run unit test cases for a specific app
      ```js
          APP=saas yarn test:cov
      ```
      Above command will run all the unit tests within apps/saas folder

  * To run all unit tests for the repo, please add below command to the `package.json`
    ```js
      "test:cov:all": "jest --runInBand --coverage --no-cache --forceExit --collectCoverageFrom=**/*.ts --testResultsProcessor=jest-sonar-reporter",
     ``` 

## Test Structure
* **Test Directory:** 
  Place all unit tests under a `__tests__` directory within the module folder or alongside the implementation files with a `.spec.ts` extension.
* **Test Naming:** 
  Use descriptive names that clearly state the behaviour being tested.
* **Stubs:** 
  Place all mock data under a `__testData__` directory within the module folder alongside the `__tests__` directory with a `.stub.ts` extension.

**Note:** Reason behind using these naming conventions is that `jest` & `sonar` has predefined config to ignore `__tests__` as well as `__testData__` directories during test case and coverage scan, which save us from explicitly adding them in ignore configurations for both.

### Understanding a Unit Test
  A unit test represents the documentation of certain feature and should be easy to understand for QA or new developers, hence the test should contain three parts:
  * What is being tested? e.g. `Update SaaS SubscriptionId For Location` function in **PublicApi Service**

  * Under what circumstances and scenarios? e.g. `when the new subscriptionId passed is already mapped to some other sub-account`

  * What is expected result? e.g Subscription update is `rejected` with error
  ```js
       describe('PublicApiService', () => {
           ...
           describe('updateSaasSubscriptionIdForLocation failure cases', () => {
              it('should throw error SUBSCRIPTION_ALREADY_MAPPED the subscriptionId passed is mapped to some other sub-account', async () => {
              // arrange
              const subscriptionAlreadyMappedErrorResp = new AppError(
                ERROR_CODE.SUBSCRIPTION_ALREADY_MAPPED,
                ErrorList,
              )
              jest
                .spyOn(locationsService, 'getById')
                .mockImplementation(async () => validLocation2Stub)
              jest
                .spyOn(locationsService, 'getBySubscriptionId')
                .mockImplementation(async () => {
                  throw subscriptionAlreadyMappedErrorResp
                })
              let errorResp: AppError

              //act
              try {
                await publicApiService.updateSaasSubscriptionIdForLocation(
                  validLocationId,
                  cust2UpdateSubscriptionStub,
                )
              } catch (err) {
                errorResp = err as AppError
              }

              //assert
              expect(errorResp).toEqual(subscriptionAlreadyMappedErrorResp)
              expect(errorResp.errorCode).toBe(ERROR_CODE.SUBSCRIPTION_ALREADY_MAPPED)
            })
         })
         ... 
       })
  ```
## Writing Tests
* Every function and file we're adding or updating _has to be unit tested_(we can work in parallel to add missing test cases for existing code).
* Every layer(controller, service, repository) should be tested individually with suitable mocks.
* Cover all the negative and positive scenarios
* Since we're not writing `integration tests` separately, we can go with mocks or for testing repository layer, we can test against the mongodb memory server, run the query and assert on response(not an ideal thing for unit tests).

* Arrange-Act-Assert (AAA) Pattern:

  Follow the AAA pattern for structuring test cases.
   * **Arrange**: Set up the initial conditions.
   * **Act**: Perform the action being tested.
   * **Assert**: Verify that the action had the expected result.
   * **Mocking Dependencies**: Use [@nestjs/testing]([@nestjs/testing](https://docs.nestjs.com/fundamentals/testing)) for creating test modules and mocking dependencies. For MongoDB, use [jest-mongodb](https://jestjs.io/docs/mongodb) for mocking.
   ```js
      describe('PublicApiService', () => {
        let mongod: MongoMemoryServer
        let mongoConnection: Connection
        let publicApiService: PublicApiService
        let subscriptionPlansRepository: SubscriptionPlansRepository
        let companySubscriptionPlanModel: Model<CompanySubscriptionPlan>

        beforeAll(async () => {
          mongod = await MongoMemoryServer.create()
          const uri = mongod.getUri()
          mongoConnection = (await connect(uri)).connection
          companySubscriptionPlanModel = mongoConnection.model(
            CompanySubscriptionPlan.name,
            CompanySubscriptionPlanSchema,
          )
          const module: TestingModule = await Test.createTestingModule({
            providers: [
              PublicApiService,
              {
                provide: getModelToken(CompanySubscriptionPlan.name),
                useValue: companySubscriptionPlanModel,
              },
              SubscriptionPlansRepository,
            ],
            exports: [],
          }).compile()

          publicApiService = module.get<PublicApiService>(PublicApiService)
          subscriptionPlansRepository = module.get<SubscriptionPlansRepository>(
            SubscriptionPlansRepository,
          )
          jest.setTimeout(200000)
        })

        afterAll(async () => {
          await mongoConnection.dropDatabase()
          await mongoConnection.close()
          await mongod.stop()
        })

        it('PublicApiService - should be defined', () => {
          expect(publicApiService).toBeDefined()
        })

        describe('getLocationsByStripeId failure cases', () => {
          it('should throw error MISSING_STRIPE_ID if both subscriptionId as well as customerId are missing', async () => {
            //Arrange
            const missingFieldsErrorResp = new AppError(
              ERROR_CODE.MISSING_STRIPE_ID,
              ErrorList,
            )
            let errorResp: AppError

            //Act
            try {
              await publicApiService.getLocationsByStripeId(missingStripeIdStub)
            } catch (err) {
              errorResp = err as AppError
            }

            //Assert
            expect(errorResp).toEqual(missingFieldsErrorResp)
            expect(errorResp.errorCode).toBe(ERROR_CODE.MISSING_STRIPE_ID)
          })
          ...
      })
   ```
## Coverage Requirements
   * **Minimum Coverage Threshold:** 
       Enforce minimum thresholds for statement, branch, function, and line coverage.

       ```js
          coverageThreshold: {
            global: {
              statements: 80,
              branches: 80,
              functions: 80,
              lines: 80,
            },
          },
       ```

   * **Excluding Files from Coverage:**
       Add the folder or file patterns to exclude
       ```js
          coveragePathIgnorePatterns: [
                'dist',
                'node_modules',
                'coverage',
                'deployments',
                'docs',
                'test',
                '__tests__',
                '__testData__',
                '.*\\.(schema|enum|interface|pipe|validator|dto|constants|error|spec|json)\\.ts$',
         ],
       ```

## Best Practices
   * **Write Tests Before Code (TDD):** Encourage Test-Driven Development wherever possible.
   * **Test for Edge Cases:** Cover edge cases, error handling, and invalid input scenarios.
   * **Use Custom Matchers:** Consider writing custom Jest matchers for common patterns to increase code readability.

## Review Process
   * **Code Reviews:** Ensure unit tests are part of the code review process.
   * **PR Template:** Include a checklist in the Pull Request template to verify that unit tests meet the guidelines.


## Continuous Integration
   * **Automate Tests:** Integrate Jest tests in the CI pipeline, ensuring that all tests pass before merging.
   * **Report to Sonar:** Include Sonar reporting as part of the CI process to enforce code quality and coverage standards.


