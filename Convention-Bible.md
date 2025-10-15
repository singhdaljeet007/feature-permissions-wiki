# The bible of Conventions and standards

This is the reference and single source of truth for various standards that we will following in SaaS Team.

## Table of contents

1. [Source directory structure and Unit test](#src_dir_structure)
   1. [Multilayer architechture design](#multilayer-architechture-design)
   2. [Naming convenstion](#naming-convenstion)
   3. [Test cases](#test-cases)
2. [GIT Flow](#3-git-flow)

   1. [Commit messages](#commit-messages)
   2. [Default branch](#default-branch)
   3. [Branching strategy/ naming/ deletions](#branching-strategy-naming-deletions)
   4. [Merge Request (MR)](#merge-request-mr)

3. [CI/CD](#ci_cd)
4. [Module Version Bump Strategy](#module-version-bump-strategy)
5. [REST Guidelines](#6-REST-Guidelines)
6. [Migrations](#7-Migrations)

## 1. Source directory structure <a name="src_dir_structure"></a>

We will follow the domain driven directory structure, where all the components and layers belonging to one domain lives under one directory. e.g

```
.
├── src
│   ├── users
│       │── __tests__
│          │── users.controller.spec.ts
│          │── ...
|          |__mocks__
|             |--users.service.ts
│       │── users.controller.ts
│       │── users.repository.ts
│       │── users.service.ts
│   ├── helpers
│   ├── server.ts
│   ├── routes
│── package.json
│── .prettierrc
│── README.md
│── tsconfig.json
│── tslint.json
.
```

### Multilayer architechture design

We are following multilayer architecture designs with the following layers:

- **controller:** this layer is responsible for exposing the gates to the client so that request can be made. This holds no business logic.
- **service:** this layer holds the various business logic.
- **repository:** responsible for interacting with data source or database and passing the data to the service layer.

### Naming convention

#### Validation Rule

- **Simple format validation (string, number, required, min, max,...):** using nest class validator for validation.
- **Business validation (planLevel, isAgencyInSaaSPlan, isWalletExists,...):** should be written in service layer.

#### Files and folders

Use camelCase

#### Variable and function name

Use camelCase

#### Class names

Use PascalCase

#### Interface names

Prefix with I and use PascalCase, e.g. interface IUser

#### Enum names

Postfix with Enum and use PascalCase, e.g. UserStatusEnum

#### Types

- Make sure every variable, function, params, etc are strictly typed
- Create interface if any layer has more than one implementation. E.g UserService might not need interface if there is only one implementation of the same.
- Don't use non-primitive boxed object like Number, String, Boolean, etc.
- Always use string, number, etc.

### Test cases

- Every function and file _has to be unit tested_ with integration test cases.

- The test cases reside in the same directory of under `__tests__`, the test files end with `.spec.ts`.
- Every layer should be tested individually with suitanle mocks.
- Cover all the negative and positive scenarios
- For testing repository layer, we should test against the mongodb memory server, run the query and assert on response.

#### Three important parts in each test names

The test represents the documentation of certain feature and should be easy to understand for QA or new developers, hence the test should contain three parts:

- What is being tested? e.g. Add a new user function in User service
- Under what cicumstances and scenarios? e.g. when the user is found in terrorist database
- What is expected result? e.g the user creation is rejected with error

```js
describe('User service', () => {
  describe('Add a new user', () => {
    it('should block user when user is found to be a scammer ', () => {
      const user = new UserService().add(newUser);
      expect(user.status).toEqual('BLOCKED');
    });
  });
});
```

## 3. GIT Flow

### Commit messages

The commit message should contain two parts as follows:

#### 1) Subject

The subject should summarize the whole change in 50 chars, followed by a blank line. The subject _should start with a capital letter_ and _should not end with a dot_.

A good commit message should be able to complete the sentence: _If applied, this commit will_ <Your commit status>. E.g:

- _If applied, this commit will_ **Add mongodb database connection configuration**
- _If applied, this commit will_ **Make user address optional during registration**

> please note the part `If applied, this commit will` shouldn't be part of commit message

#### 2) Body

In the body we will write what and why has changed. In most of the commits we might not have the body to explain in detail.

### Default branch

- **staging** branch will be our default branch to raise MRs (unstable branch)
- **master** branch will be release branch with tagging (stable branch, prod ready)

_The staging and master branch should be protected_

### Branching strategy/ naming/ deletions

- All _feature_ branches should follow the template `feat/<clickup_task_id>_<feature_name>_`. eg: _feature/Cu-1dfhuvw-db-upgrade_ (Cu-1dfhuvw can be the Clickup ticket) and should be targeted to master branch.
- All _fixes_ need to raised with template fix/<clickup-ticket_id>-<bug_to_be_fixed>_. eg: _fix/Cu-4wfgsqv_null_check_
- If feature for which _fixes_ being raised are not present in _master_ fixes needs to be raised to _staging_ branch.
- If feature for which*fixes being raised are present in \_master* fixes needs to be raised to _master_. And same changes needs to brought to `staging` from `master`

### Merge Request (MR)

- Minimum of **two approvals** by the team members. More the better
- MR link to be pasted in Slack(saas-isv-devs channel) to notify fellow developers to review
- While suggesting changes in MR reviewer to be as verbose as possible and recommened alternate approach with code example, if suits
- MR subject should follow the template _[ Clickup Card Id ] < Short description >_. ex: _[Cu-1dfhuvw] Add instrumentation for custom events_
- MR subject should follow the commit message subject, mentioned previously
- MRs to _staging_ branch should be squashed and feature branch should be deleted
- MRs to _master_ branch shouldn't be squashed and fix branch should be deleted

## 4. CI/CD

The CI/CD pipeline would run on Jenkins. All the merge request to stagng has to pass the CI pipeline.

## 5. Module Version Bump Strategy

We will follow https://semver.org/ for versioning strategy

To Summarize:

`<version core> ::= <major> "." <minor> "." <patch>`

All breaking changes should be under `major`.

## 6. REST Guidelines

https://restfulapi.net/
eg.
`<ms-name>/saas-dashboard/{:locationId}/active-subscription-plan`

## 7. Migrations

Any change to mongodb enity (insertion, deletion, indexing, collation etc of fields) should be done via migrations.
