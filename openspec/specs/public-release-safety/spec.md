# public-release-safety Specification

## Purpose
TBD - created by archiving change secure-public-release. Update Purpose after archive.
## Requirements
### Requirement: Public checkout avoids production infrastructure
The app SHALL default to local or placeholder infrastructure and MUST require explicit build configuration to target a deployed backend or Firebase project.

#### Scenario: Fresh public checkout
- **WHEN** a contributor clones and analyzes the repository without private configuration
- **THEN** the source contains no live production Firebase project or API endpoint

### Requirement: Sensitive values are not logged
The app MUST NOT log authentication token fragments, backend response bodies, or notification payload contents.

#### Scenario: Authenticated request fails
- **WHEN** an authenticated backend request returns an error
- **THEN** logs contain status metadata only and no token or response body

### Requirement: Shared content writes are trusted
Firestore rules MUST deny writes to shared reflections unless the authenticated token carries an administrator claim.

#### Scenario: Anonymous user attempts shared write
- **WHEN** an anonymously authenticated user writes to `shared_reflections`
- **THEN** Firestore denies the write

### Requirement: Public repository excludes internal artifacts
The repository MUST ignore internal agent frameworks, execution evidence, local secrets, and generated configuration artifacts that are not project source.

#### Scenario: Developer runs local agent tools
- **WHEN** local agent evidence is generated
- **THEN** Git does not stage those files by default
