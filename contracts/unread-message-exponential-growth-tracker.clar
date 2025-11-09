;; title: unread-message-exponential-growth-tracker
;; version: 1.0.0
;; summary: Tracks unread message exponential growth patterns
;; description: Monitors and plots the "I'll check later" spiral into four-digit territory

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-count (err u101))
(define-constant err-not-found (err u102))
(define-constant err-invalid-timestamp (err u103))
(define-constant err-unauthorized (err u104))

;; Growth thresholds for alert levels
(define-constant threshold-warning u50)
(define-constant threshold-critical u100)
(define-constant threshold-extreme u500)
(define-constant threshold-apocalyptic u1000)

;; data vars
;;
(define-data-var total-tracked-users uint u0)
(define-data-var global-notification-count uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;

;; User notification tracking
(define-map user-notifications
  { user: principal }
  {
    current-count: uint,
    peak-count: uint,
    last-updated: uint,
    first-tracked: uint,
    total-updates: uint
  }
)

;; Historical growth records
(define-map notification-history
  { user: principal, timestamp: uint }
  {
    count: uint,
    growth-rate: uint,
    alert-level: (string-ascii 20)
  }
)

;; Growth rate tracking
(define-map user-growth-stats
  { user: principal }
  {
    average-growth-rate: uint,
    max-growth-rate: uint,
    growth-events: uint,
    exponential-events: uint
  }
)

;; Alert status tracking
(define-map user-alerts
  { user: principal }
  {
    warning-count: uint,
    critical-count: uint,
    extreme-count: uint,
    apocalyptic-count: uint
  }
)

;; private functions
;;

(define-private (calculate-growth-rate (old-count uint) (new-count uint))
  (if (is-eq old-count u0)
    u0
    (if (> new-count old-count)
      (/ (* (- new-count old-count) u100) old-count)
      u0
    )
  )
)

(define-private (determine-alert-level (count uint))
  (if (>= count threshold-apocalyptic)
    "apocalyptic"
    (if (>= count threshold-extreme)
      "extreme"
      (if (>= count threshold-critical)
        "critical"
        (if (>= count threshold-warning)
          "warning"
          "normal"
        )
      )
    )
  )
)

(define-private (is-exponential-growth (growth-rate uint))
  (>= growth-rate u150)
)

(define-private (update-alert-counters (user principal) (alert-level (string-ascii 20)))
  (let
    (
      (current-alerts (default-to
        { warning-count: u0, critical-count: u0, extreme-count: u0, apocalyptic-count: u0 }
        (map-get? user-alerts { user: user })
      ))
    )
    (map-set user-alerts
      { user: user }
      (if (is-eq alert-level "warning")
        (merge current-alerts { warning-count: (+ (get warning-count current-alerts) u1) })
        (if (is-eq alert-level "critical")
          (merge current-alerts { critical-count: (+ (get critical-count current-alerts) u1) })
          (if (is-eq alert-level "extreme")
            (merge current-alerts { extreme-count: (+ (get extreme-count current-alerts) u1) })
            (if (is-eq alert-level "apocalyptic")
              (merge current-alerts { apocalyptic-count: (+ (get apocalyptic-count current-alerts) u1) })
              current-alerts
            )
          )
        )
      )
    )
    (ok true)
  )
)

;; public functions
;;

(define-public (track-notification-count (count uint))
  (let
    (
      (user tx-sender)
      (current-time stacks-block-height)
      (user-data (map-get? user-notifications { user: user }))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (> count u0) err-invalid-count)
    
    (match user-data
      existing-data
      (let
        (
          (old-count (get current-count existing-data))
          (growth-rate (calculate-growth-rate old-count count))
          (alert-level (determine-alert-level count))
          (is-exponential (is-exponential-growth growth-rate))
        )
        ;; Update user notifications
        (map-set user-notifications
          { user: user }
          {
            current-count: count,
            peak-count: (if (> count (get peak-count existing-data)) count (get peak-count existing-data)),
            last-updated: current-time,
            first-tracked: (get first-tracked existing-data),
            total-updates: (+ (get total-updates existing-data) u1)
          }
        )
        
        ;; Record history
        (map-set notification-history
          { user: user, timestamp: current-time }
          {
            count: count,
            growth-rate: growth-rate,
            alert-level: alert-level
          }
        )
        
        ;; Update growth stats
        (let
          (
            (growth-stats (default-to
              { average-growth-rate: u0, max-growth-rate: u0, growth-events: u0, exponential-events: u0 }
              (map-get? user-growth-stats { user: user })
            ))
          )
          (map-set user-growth-stats
            { user: user }
            {
              average-growth-rate: (/ (+ (* (get average-growth-rate growth-stats) (get growth-events growth-stats)) growth-rate) (+ (get growth-events growth-stats) u1)),
              max-growth-rate: (if (> growth-rate (get max-growth-rate growth-stats)) growth-rate (get max-growth-rate growth-stats)),
              growth-events: (+ (get growth-events growth-stats) u1),
              exponential-events: (if is-exponential (+ (get exponential-events growth-stats) u1) (get exponential-events growth-stats))
            }
          )
        )
        
        ;; Update alert counters
        (unwrap-panic (update-alert-counters user alert-level))
        
        ;; Update global stats
        (var-set global-notification-count (+ (var-get global-notification-count) count))
        
        (ok true)
      )
      ;; First time tracking for this user
      (begin
        (map-set user-notifications
          { user: user }
          {
            current-count: count,
            peak-count: count,
            last-updated: current-time,
            first-tracked: current-time,
            total-updates: u1
          }
        )
        
        (map-set notification-history
          { user: user, timestamp: current-time }
          {
            count: count,
            growth-rate: u0,
            alert-level: (determine-alert-level count)
          }
        )
        
        (map-set user-growth-stats
          { user: user }
          { average-growth-rate: u0, max-growth-rate: u0, growth-events: u0, exponential-events: u0 }
        )
        
        (var-set total-tracked-users (+ (var-get total-tracked-users) u1))
        (var-set global-notification-count (+ (var-get global-notification-count) count))
        
        (ok true)
      )
    )
  )
)

(define-public (reset-notification-count)
  (let
    (
      (user tx-sender)
      (user-data (map-get? user-notifications { user: user }))
    )
    (asserts! (is-some user-data) err-not-found)
    
    (map-set user-notifications
      { user: user }
      (merge (unwrap-panic user-data) { current-count: u0, last-updated: stacks-block-height })
    )
    
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (resume-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; read only functions
;;

(define-read-only (get-user-notifications (user principal))
  (ok (map-get? user-notifications { user: user }))
)

(define-read-only (get-notification-history (user principal) (timestamp uint))
  (ok (map-get? notification-history { user: user, timestamp: timestamp }))
)

(define-read-only (get-user-growth-stats (user principal))
  (ok (map-get? user-growth-stats { user: user }))
)

(define-read-only (get-user-alerts (user principal))
  (ok (map-get? user-alerts { user: user }))
)

(define-read-only (get-total-tracked-users)
  (ok (var-get total-tracked-users))
)

(define-read-only (get-global-notification-count)
  (ok (var-get global-notification-count))
)

(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-current-alert-level (user principal))
  (match (map-get? user-notifications { user: user })
    user-data
    (ok (some (determine-alert-level (get current-count user-data))))
    (ok none)
  )
)

