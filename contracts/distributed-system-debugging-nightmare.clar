;; title: distributed-system-debugging-nightmare
;; version: 1.0.0
;; summary: Tracks hours spent finding bugs across services vs monolithic debugging time
;; description: Quantifies the debugging complexity nightmare of distributed systems
;;              compared to the simplicity of monolithic architectures

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-report (err u201))
(define-constant err-report-not-found (err u202))
(define-constant err-zero-time (err u203))
(define-constant err-invalid-id (err u204))
(define-constant err-too-many-services (err u205))

;; Thresholds and limits
(define-constant min-services u1)
(define-constant max-services u100)
(define-constant min-debug-time u1)
(define-constant min-monolith-time u1)
(define-constant complexity-multiplier u10)

;; data vars
(define-data-var report-counter uint u0)
(define-data-var total-reports-submitted uint u0)
(define-data-var total-distributed-hours uint u0)
(define-data-var total-monolith-hours uint u0)
(define-data-var system-enabled bool true)

;; data maps
(define-map debugging-reports
  { report-id: uint }
  {
    reporter: principal,
    num-services-involved: uint,
    distributed-debug-hours: uint,
    estimated-monolith-hours: uint,
    service-dependency-depth: uint,
    complexity-score: uint,
    timestamp: uint,
    bug-description: (string-ascii 200),
    resolved: bool
  }
)

(define-map user-reports-count
  { user: principal }
  { reports: uint, total-hours: uint }
)

(define-map complexity-leaderboard
  { score: uint }
  { report-id: uint, reporter: principal }
)

(define-map service-bug-frequency
  { num-services: uint }
  { occurrence-count: uint, total-hours: uint }
)

;; private functions

;; Calculate debugging complexity score
;; Score = (distributed-hours * services * dependency-depth) / monolith-hours
;; Higher score = bigger nightmare
(define-private (calculate-complexity-score
  (distributed-hours uint)
  (monolith-hours uint)
  (num-services uint)
  (dependency-depth uint))
  (let
    (
      (service-complexity-factor (* num-services dependency-depth))
      (time-ratio (/ (* distributed-hours complexity-multiplier) monolith-hours))
    )
    (* service-complexity-factor time-ratio)
  )
)

;; Validate report inputs
(define-private (validate-report-inputs
  (services uint)
  (distributed-hours uint)
  (monolith-hours uint)
  (dependency-depth uint))
  (and
    (>= services min-services)
    (<= services max-services)
    (>= distributed-hours min-debug-time)
    (>= monolith-hours min-monolith-time)
    (>= dependency-depth u1)
    (> distributed-hours monolith-hours) ;; Distributed should take longer!
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (hours uint))
  (let
    (
      (current-stats (default-to 
        { reports: u0, total-hours: u0 }
        (map-get? user-reports-count { user: user })))
    )
    (map-set user-reports-count
      { user: user }
      { 
        reports: (+ (get reports current-stats) u1),
        total-hours: (+ (get total-hours current-stats) hours)
      }
    )
  )
)

;; Update service frequency tracking
(define-private (update-service-frequency (num-services uint) (hours uint))
  (let
    (
      (current-stats (default-to
        { occurrence-count: u0, total-hours: u0 }
        (map-get? service-bug-frequency { num-services: num-services })))
    )
    (map-set service-bug-frequency
      { num-services: num-services }
      {
        occurrence-count: (+ (get occurrence-count current-stats) u1),
        total-hours: (+ (get total-hours current-stats) hours)
      }
    )
  )
)

;; public functions

;; Submit a debugging nightmare report
(define-public (submit-report
  (num-services uint)
  (distributed-hours uint)
  (monolith-hours uint)
  (dependency-depth uint)
  (bug-description (string-ascii 200)))
  (let
    (
      (report-id (+ (var-get report-counter) u1))
      (complexity (calculate-complexity-score distributed-hours monolith-hours num-services dependency-depth))
      (current-block stacks-block-height)
    )
    ;; Validate system is enabled
    (asserts! (var-get system-enabled) err-owner-only)
    ;; Validate inputs
    (asserts! (validate-report-inputs num-services distributed-hours monolith-hours dependency-depth) 
              err-invalid-report)
    
    ;; Store the report
    (map-set debugging-reports
      { report-id: report-id }
      {
        reporter: tx-sender,
        num-services-involved: num-services,
        distributed-debug-hours: distributed-hours,
        estimated-monolith-hours: monolith-hours,
        service-dependency-depth: dependency-depth,
        complexity-score: complexity,
        timestamp: current-block,
        bug-description: bug-description,
        resolved: false
      }
    )
    
    ;; Store in leaderboard
    (map-set complexity-leaderboard
      { score: complexity }
      { report-id: report-id, reporter: tx-sender }
    )
    
    ;; Update statistics
    (var-set report-counter report-id)
    (var-set total-reports-submitted (+ (var-get total-reports-submitted) u1))
    (var-set total-distributed-hours (+ (var-get total-distributed-hours) distributed-hours))
    (var-set total-monolith-hours (+ (var-get total-monolith-hours) monolith-hours))
    
    (update-user-stats tx-sender distributed-hours)
    (update-service-frequency num-services distributed-hours)
    
    (ok report-id)
  )
)

;; Mark report as resolved
(define-public (mark-resolved (report-id uint))
  (let
    (
      (report (unwrap! (map-get? debugging-reports { report-id: report-id }) err-report-not-found))
    )
    ;; Only reporter can mark as resolved
    (asserts! (is-eq tx-sender (get reporter report)) err-owner-only)
    
    (map-set debugging-reports
      { report-id: report-id }
      (merge report { resolved: true })
    )
    (ok true)
  )
)

;; Toggle system enabled status (owner only)
(define-public (toggle-system)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set system-enabled (not (var-get system-enabled)))
    (ok (var-get system-enabled))
  )
)

;; read only functions

;; Get report by ID
(define-read-only (get-report (report-id uint))
  (ok (map-get? debugging-reports { report-id: report-id }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-reports-count { user: user }))
)

;; Get total reports submitted
(define-read-only (get-total-reports)
  (ok (var-get total-reports-submitted))
)

;; Get aggregate debugging hours comparison
(define-read-only (get-hours-comparison)
  (ok {
    distributed-hours: (var-get total-distributed-hours),
    monolith-hours: (var-get total-monolith-hours),
    hours-wasted: (- (var-get total-distributed-hours) (var-get total-monolith-hours))
  })
)

;; Get report counter
(define-read-only (get-report-counter)
  (ok (var-get report-counter))
)

;; Get system status
(define-read-only (get-system-status)
  (ok (var-get system-enabled))
)

;; Preview complexity score calculation
(define-read-only (preview-complexity
  (distributed-hours uint)
  (monolith-hours uint)
  (num-services uint)
  (dependency-depth uint))
  (begin
    (asserts! (> monolith-hours u0) err-zero-time)
    (ok (calculate-complexity-score distributed-hours monolith-hours num-services dependency-depth))
  )
)

;; Get leaderboard entry by score
(define-read-only (get-leaderboard-entry (score uint))
  (ok (map-get? complexity-leaderboard { score: score }))
)

;; Get service frequency statistics
(define-read-only (get-service-frequency (num-services uint))
  (ok (map-get? service-bug-frequency { num-services: num-services }))
)

;; Check if report exists
(define-read-only (report-exists (report-id uint))
  (ok (is-some (map-get? debugging-reports { report-id: report-id })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

