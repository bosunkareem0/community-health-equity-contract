Add Community Health Equity Smart Contracts

## Overview

This pull request introduces core smart contracts for the Community Health Equity system, providing tools for health disparity identification and social determinant support.

## What's Changed

### New Smart Contracts

1. **Health Disparity Identification and Intervention Contract** (`health-disparity-identification-and-intervention.clar`)
   - Health disparity registration and tracking (270 lines)
   - Intervention program management
   - Community profile registration
   - Priority scoring system

2. **Social Determinant Addressing and Support Contract** (`social-determinant-addressing-and-support.clar`)
   - Social determinant assessments with weighted scoring (341 lines)
   - Support program creation and management
   - Participant enrollment and tracking
   - Resource allocation system

## Key Features

- Multi-factor health disparity assessment
- Comprehensive intervention tracking
- Social determinant risk scoring
- Community-driven program management
- Resource allocation and distribution

## Technical Implementation

- Pure Clarity implementation without external dependencies
- Comprehensive input validation
- Privacy-conscious data handling
- Community-focused design

## Testing & Validation

✔ 2 contracts checked with expected warnings
All contracts pass Clarinet syntax validation.

## Checklist

- [x] Smart contracts implemented with 150+ lines each
- [x] Clarinet syntax validation passed
- [x] No external dependencies used
- [x] Community health equity focus maintained
- [x] Input validation implemented
- [x] Read-only functions for data access
