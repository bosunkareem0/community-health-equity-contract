;; Social Determinant Addressing and Support Smart Contract
;; Community Health Equity System

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_INVALID_INPUT (err u400))
(define-constant ERR_NOT_FOUND (err u404))
(define-constant ERR_ALREADY_EXISTS (err u409))

;; Social determinant categories
(define-constant DETERMINANT_ECONOMIC u1)
(define-constant DETERMINANT_EDUCATION u2)
(define-constant DETERMINANT_HOUSING u3)
(define-constant DETERMINANT_FOOD u4)
(define-constant DETERMINANT_TRANSPORTATION u5)
(define-constant DETERMINANT_SOCIAL u6)

;; Support program status
(define-constant PROGRAM_PLANNED u1)
(define-constant PROGRAM_ACTIVE u2)
(define-constant PROGRAM_SUSPENDED u3)
(define-constant PROGRAM_COMPLETED u4)

;; Data Variables
(define-data-var next-assessment-id uint u1)
(define-data-var next-program-id uint u1)
(define-data-var next-resource-id uint u1)
(define-data-var total-assessments uint u0)
(define-data-var active-programs uint u0)

;; Data Maps
(define-map social-determinant-assessments
  uint ;; assessment-id
  {
    individual-id: (string-ascii 100),
    assessor: principal,
    assessment-date: uint,
    economic-stability-score: uint,
    education-access-score: uint,
    health-care-access-score: uint,
    neighborhood-environment-score: uint,
    social-community-score: uint,
    overall-risk-score: uint,
    priority-needs: (list 5 uint),
    intervention-recommendations: (string-ascii 1000),
    follow-up-required: bool
  }
)

(define-map support-programs
  uint ;; program-id
  {
    program-name: (string-ascii 200),
    coordinator: principal,
    target-determinant: uint,
    description: (string-ascii 1000),
    target-population: (string-ascii 300),
    service-delivery-method: (string-ascii 200),
    start-date: uint,
    end-date: (optional uint),
    budget-allocated: uint,
    budget-utilized: uint,
    participants-enrolled: uint,
    participants-completed: uint,
    status: uint,
    success-metrics: (string-ascii 500)
  }
)

(define-map resource-allocations
  uint ;; resource-id
  {
    program-id: uint,
    resource-type: (string-ascii 100),
    resource-description: (string-ascii 500),
    quantity-available: uint,
    quantity-allocated: uint,
    unit-cost: uint,
    provider: principal,
    allocation-date: uint,
    distribution-status: uint,
    beneficiary-count: uint
  }
)

(define-map participant-profiles
  { program-id: uint, participant: principal }
  {
    enrollment-date: uint,
    completion-date: (optional uint),
    participation-status: uint,
    progress-score: uint,
    services-received: (list 10 (string-ascii 50)),
    satisfaction-rating: uint,
    case-worker: (optional principal),
    follow-up-scheduled: bool
  }
)

(define-map community-partnerships
  { community-id: uint, partner-organization: principal }
  {
    partnership-type: (string-ascii 100),
    services-provided: (string-ascii 500),
    start-date: uint,
    contact-person: principal,
    active: bool,
    performance-rating: uint
  }
)

;; Private Functions
(define-private (calculate-overall-risk-score
  (economic uint) (education uint) (healthcare uint) (neighborhood uint) (social uint)
)
  (let (
    (weighted-score (+ (* economic u25)
                      (* education u20)
                      (* healthcare u25)
                      (* neighborhood u15)
                      (* social u15)))
  )
    (/ weighted-score u100)
  )
)

(define-private (validate-determinant-category (category uint))
  (and (>= category DETERMINANT_ECONOMIC) (<= category DETERMINANT_SOCIAL))
)

(define-private (determine-priority-needs
  (economic uint) (education uint) (healthcare uint) (neighborhood uint) (social uint)
)
  (let (
    (needs (list))
  )
    (unwrap-panic (as-max-len?
      (concat (if (< economic u50) (list DETERMINANT_ECONOMIC) (list))
      (concat (if (< education u50) (list DETERMINANT_EDUCATION) (list))
      (concat (if (< healthcare u50) (list DETERMINANT_HOUSING) (list))
              (if (< neighborhood u50) (list DETERMINANT_FOOD) (list)))))
      u5))
  )
)

;; Public Functions
(define-public (conduct-social-determinant-assessment
  (individual-id (string-ascii 100))
  (economic-stability-score uint)
  (education-access-score uint)
  (health-care-access-score uint)
  (neighborhood-environment-score uint)
  (social-community-score uint)
  (intervention-recommendations (string-ascii 1000))
)
  (let (
    (assessment-id (var-get next-assessment-id))
    (overall-risk (calculate-overall-risk-score economic-stability-score education-access-score
                                              health-care-access-score neighborhood-environment-score
                                              social-community-score))
    (priority-needs (determine-priority-needs economic-stability-score education-access-score
                                            health-care-access-score neighborhood-environment-score
                                            social-community-score))
  )
    (asserts! (> (len individual-id) u0) ERR_INVALID_INPUT)
    (asserts! (and (<= economic-stability-score u100) (<= education-access-score u100)
                   (<= health-care-access-score u100) (<= neighborhood-environment-score u100)
                   (<= social-community-score u100)) ERR_INVALID_INPUT)
    
    (map-set social-determinant-assessments
      assessment-id
      {
        individual-id: individual-id,
        assessor: tx-sender,
        assessment-date: block-height,
        economic-stability-score: economic-stability-score,
        education-access-score: education-access-score,
        health-care-access-score: health-care-access-score,
        neighborhood-environment-score: neighborhood-environment-score,
        social-community-score: social-community-score,
        overall-risk-score: overall-risk,
        priority-needs: priority-needs,
        intervention-recommendations: intervention-recommendations,
        follow-up-required: (> overall-risk u70)
      }
    )
    
    (var-set next-assessment-id (+ assessment-id u1))
    (var-set total-assessments (+ (var-get total-assessments) u1))
    
    (ok assessment-id)
  )
)

(define-public (create-support-program
  (program-name (string-ascii 200))
  (target-determinant uint)
  (description (string-ascii 1000))
  (target-population (string-ascii 300))
  (service-delivery-method (string-ascii 200))
  (budget-allocated uint)
  (success-metrics (string-ascii 500))
)
  (let (
    (program-id (var-get next-program-id))
  )
    (asserts! (> (len program-name) u0) ERR_INVALID_INPUT)
    (asserts! (validate-determinant-category target-determinant) ERR_INVALID_INPUT)
    (asserts! (> budget-allocated u0) ERR_INVALID_INPUT)
    
    (map-set support-programs
      program-id
      {
        program-name: program-name,
        coordinator: tx-sender,
        target-determinant: target-determinant,
        description: description,
        target-population: target-population,
        service-delivery-method: service-delivery-method,
        start-date: block-height,
        end-date: none,
        budget-allocated: budget-allocated,
        budget-utilized: u0,
        participants-enrolled: u0,
        participants-completed: u0,
        status: PROGRAM_PLANNED,
        success-metrics: success-metrics
      }
    )
    
    (var-set next-program-id (+ program-id u1))
    (var-set active-programs (+ (var-get active-programs) u1))
    
    (ok program-id)
  )
)

(define-public (enroll-participant
  (program-id uint)
  (participant principal)
  (case-worker (optional principal))
)
  (let (
    (program (unwrap! (map-get? support-programs program-id) ERR_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get coordinator program)) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (get status program) PROGRAM_ACTIVE) ERR_INVALID_INPUT)
    
    (asserts! (is-none (map-get? participant-profiles { program-id: program-id, participant: participant }))
              ERR_ALREADY_EXISTS)
    
    (map-set participant-profiles
      { program-id: program-id, participant: participant }
      {
        enrollment-date: block-height,
        completion-date: none,
        participation-status: u1,
        progress-score: u0,
        services-received: (list),
        satisfaction-rating: u0,
        case-worker: case-worker,
        follow-up-scheduled: false
      }
    )
    
    (map-set support-programs
      program-id
      (merge program {
        participants-enrolled: (+ (get participants-enrolled program) u1)
      })
    )
    
    (ok true)
  )
)

(define-public (allocate-resources
  (program-id uint)
  (resource-type (string-ascii 100))
  (resource-description (string-ascii 500))
  (quantity-available uint)
  (unit-cost uint)
)
  (let (
    (resource-id (var-get next-resource-id))
    (program (unwrap! (map-get? support-programs program-id) ERR_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get coordinator program)) ERR_NOT_AUTHORIZED)
    (asserts! (> quantity-available u0) ERR_INVALID_INPUT)
    (asserts! (> (len resource-type) u0) ERR_INVALID_INPUT)
    
    (map-set resource-allocations
      resource-id
      {
        program-id: program-id,
        resource-type: resource-type,
        resource-description: resource-description,
        quantity-available: quantity-available,
        quantity-allocated: u0,
        unit-cost: unit-cost,
        provider: tx-sender,
        allocation-date: block-height,
        distribution-status: u1,
        beneficiary-count: u0
      }
    )
    
    (var-set next-resource-id (+ resource-id u1))
    (ok resource-id)
  )
)

;; Read-only functions
(define-read-only (get-assessment-details (assessment-id uint))
  (map-get? social-determinant-assessments assessment-id)
)

(define-read-only (get-support-program (program-id uint))
  (map-get? support-programs program-id)
)

(define-read-only (get-participant-profile (program-id uint) (participant principal))
  (map-get? participant-profiles { program-id: program-id, participant: participant })
)

(define-read-only (get-resource-allocation (resource-id uint))
  (map-get? resource-allocations resource-id)
)

(define-read-only (get-system-metrics)
  {
    total-assessments: (var-get total-assessments),
    active-programs: (var-get active-programs)
  }
)

(define-read-only (is-contract-owner (user principal))
  (is-eq user CONTRACT_OWNER)
)


;; title: social-determinant-addressing-and-support
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

