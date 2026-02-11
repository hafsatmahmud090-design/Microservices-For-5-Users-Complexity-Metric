;; title: kubernetes-overkill-coefficient
;; version: 1.0.0
;; summary: Measures K8s cluster complexity vs actual user load
;; description: Tracks the inverse relationship between infrastructure complexity
;;              and actual system utilization to quantify over-engineering

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-metric (err u101))
(define-constant err-metric-not-found (err u102))
(define-constant err-zero-users (err u103))
(define-constant err-invalid-id (err u104))

;; Minimum thresholds for metrics
(define-constant min-services u1)
(define-constant min-queues u0)
(define-constant min-databases u1)
(define-constant min-users u1)
(define-constant min-cost u1)

;; data vars
(define-data-var metric-counter uint u0)
(define-data-var total-metrics-submitted uint u0)
(define-data-var system-active bool true)

;; data maps
(define-map metrics
  { metric-id: uint }
  {
    submitter: principal,
    num-services: uint,
    num-queues: uint,
    num-databases: uint,
    actual-users: uint,
    infrastructure-cost: uint,
    overkill-coefficient: uint,
    timestamp: uint,
    system-name: (string-ascii 100)
  }
)

(define-map user-submission-count
  { user: principal }
  { count: uint }
)

(define-map coefficient-rankings
  { coefficient: uint }
  { metric-id: uint, submitter: principal }
)

;; private functions

;; Calculate overkill coefficient: (services + queues + databases) * cost / users
;; Higher coefficient = more overkill
(define-private (calculate-overkill-coefficient 
  (services uint) 
  (queues uint) 
  (databases uint) 
  (cost uint) 
  (users uint))
  (let
    (
      (infrastructure-complexity (+ (+ services queues) databases))
      (cost-per-user (/ cost users))
    )
    ;; Multiply complexity by cost-per-user for final coefficient
    (* infrastructure-complexity cost-per-user)
  )
)

;; Validate metric inputs
(define-private (validate-metric-inputs
  (services uint)
  (queues uint)
  (databases uint)
  (users uint)
  (cost uint))
  (and
    (>= services min-services)
    (>= queues min-queues)
    (>= databases min-databases)
    (>= users min-users)
    (>= cost min-cost)
  )
)

;; Increment user submission count
(define-private (increment-user-submissions (user principal))
  (let
    (
      (current-count (default-to u0 
        (get count (map-get? user-submission-count { user: user }))))
    )
    (map-set user-submission-count
      { user: user }
      { count: (+ current-count u1) }
    )
  )
)

;; public functions

;; Submit a new metric
(define-public (submit-metric
  (services uint)
  (queues uint)
  (databases uint)
  (users uint)
  (cost uint)
  (system-name (string-ascii 100)))
  (let
    (
      (metric-id (+ (var-get metric-counter) u1))
      (coefficient (calculate-overkill-coefficient services queues databases cost users))
      (current-block stacks-block-height)
    )
    ;; Validate system is active
    (asserts! (var-get system-active) err-owner-only)
    ;; Validate inputs
    (asserts! (validate-metric-inputs services queues databases users cost) err-invalid-metric)
    
    ;; Store the metric
    (map-set metrics
      { metric-id: metric-id }
      {
        submitter: tx-sender,
        num-services: services,
        num-queues: queues,
        num-databases: databases,
        actual-users: users,
        infrastructure-cost: cost,
        overkill-coefficient: coefficient,
        timestamp: current-block,
        system-name: system-name
      }
    )
    
    ;; Store coefficient ranking
    (map-set coefficient-rankings
      { coefficient: coefficient }
      { metric-id: metric-id, submitter: tx-sender }
    )
    
    ;; Update counters
    (var-set metric-counter metric-id)
    (var-set total-metrics-submitted (+ (var-get total-metrics-submitted) u1))
    (increment-user-submissions tx-sender)
    
    (ok metric-id)
  )
)

;; Toggle system active status (owner only)
(define-public (toggle-system-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set system-active (not (var-get system-active)))
    (ok (var-get system-active))
  )
)

;; read only functions

;; Get metric by ID
(define-read-only (get-metric (metric-id uint))
  (ok (map-get? metrics { metric-id: metric-id }))
)

;; Get user submission count
(define-read-only (get-user-submissions (user principal))
  (ok (default-to u0 
    (get count (map-get? user-submission-count { user: user }))))
)

;; Get total metrics submitted
(define-read-only (get-total-metrics)
  (ok (var-get total-metrics-submitted))
)

;; Get current metric counter
(define-read-only (get-metric-counter)
  (ok (var-get metric-counter))
)

;; Get system active status
(define-read-only (get-system-status)
  (ok (var-get system-active))
)

;; Calculate coefficient for given inputs (read-only preview)
(define-read-only (preview-coefficient
  (services uint)
  (queues uint)
  (databases uint)
  (cost uint)
  (users uint))
  (begin
    (asserts! (> users u0) err-zero-users)
    (ok (calculate-overkill-coefficient services queues databases cost users))
  )
)

;; Get ranking by coefficient
(define-read-only (get-ranking-by-coefficient (coefficient uint))
  (ok (map-get? coefficient-rankings { coefficient: coefficient }))
)

;; Check if metric exists
(define-read-only (metric-exists (metric-id uint))
  (ok (is-some (map-get? metrics { metric-id: metric-id })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

