;; title: mark-all-as-read-shame-detector
;; version: 1.0.0
;; summary: Detects mass notification clearing events
;; description: Flags the moment you give up and nuke everything

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-amount (err u201))
(define-constant err-not-found (err u202))
(define-constant err-invalid-timestamp (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-insufficient-data (err u205))

;; Shame level thresholds based on clearing frequency
(define-constant shame-threshold-low u3)
(define-constant shame-threshold-medium u10)
(define-constant shame-threshold-high u25)
(define-constant shame-threshold-extreme u50)

;; Minimum amount for mass clearing detection
(define-constant min-mass-clear-amount u20)

;; data vars
;;
(define-data-var total-shame-events uint u0)
(define-data-var global-cleared-count uint u0)
(define-data-var contract-active bool true)
(define-data-var total-participants uint u0)

;; data maps
;;

;; User clearing history
(define-map user-clearing-record
  { user: principal }
  {
    total-clears: uint,
    total-cleared-amount: uint,
    last-clear-timestamp: uint,
    first-clear-timestamp: uint,
    largest-single-clear: uint
  }
)

;; Individual clearing events
(define-map clearing-events
  { user: principal, event-id: uint }
  {
    amount-cleared: uint,
    timestamp: uint,
    shame-score: uint,
    was-mass-clear: bool
  }
)

;; Shame metrics
(define-map user-shame-stats
  { user: principal }
  {
    current-shame-level: (string-ascii 20),
    total-shame-score: uint,
    mass-clear-count: uint,
    consecutive-clears: uint,
    last-shame-level: (string-ascii 20)
  }
)

;; Behavioral patterns
(define-map user-behavior-patterns
  { user: principal }
  {
    average-clear-interval: uint,
    shortest-interval: uint,
    avoidance-score: uint,
    panic-clear-count: uint
  }
)

;; Leaderboard tracking (highest shame)
(define-map shame-leaderboard
  { user: principal }
  {
    rank-score: uint,
    last-updated: uint
  }
)

;; private functions
;;

(define-private (calculate-shame-score (amount uint) (clear-count uint))
  (let
    (
      (base-score (/ amount u10))
      (frequency-multiplier (if (> clear-count u10) u3 (if (> clear-count u5) u2 u1)))
    )
    (* base-score frequency-multiplier)
  )
)

(define-private (determine-shame-level (total-clears uint))
  (if (>= total-clears shame-threshold-extreme)
    "extreme"
    (if (>= total-clears shame-threshold-high)
      "high"
      (if (>= total-clears shame-threshold-medium)
        "medium"
        (if (>= total-clears shame-threshold-low)
          "low"
          "none"
        )
      )
    )
  )
)

(define-private (is-mass-clear (amount uint))
  (>= amount min-mass-clear-amount)
)

(define-private (is-panic-clear (time-since-last uint))
  (<= time-since-last u10)
)

(define-private (calculate-avoidance-score (clear-count uint) (interval uint))
  (if (is-eq interval u0)
    u0
    (/ (* clear-count u100) interval)
  )
)

(define-private (update-behavior-patterns 
  (user principal) 
  (current-time uint) 
  (last-time uint)
  (is-panic bool))
  (let
    (
      (interval (if (> current-time last-time) (- current-time last-time) u0))
      (patterns (default-to
        { average-clear-interval: u0, shortest-interval: u999999, avoidance-score: u0, panic-clear-count: u0 }
        (map-get? user-behavior-patterns { user: user })
      ))
      (clear-record (unwrap-panic (map-get? user-clearing-record { user: user })))
      (total-clears (get total-clears clear-record))
    )
    (map-set user-behavior-patterns
      { user: user }
      {
        average-clear-interval: (if (> total-clears u1) 
          (/ (+ (* (get average-clear-interval patterns) (- total-clears u1)) interval) total-clears)
          interval
        ),
        shortest-interval: (if (and (> interval u0) (< interval (get shortest-interval patterns))) 
          interval 
          (get shortest-interval patterns)
        ),
        avoidance-score: (calculate-avoidance-score total-clears interval),
        panic-clear-count: (if is-panic 
          (+ (get panic-clear-count patterns) u1) 
          (get panic-clear-count patterns)
        )
      }
    )
    (ok true)
  )
)

;; public functions
;;

(define-public (record-clear-event (amount uint))
  (let
    (
      (user tx-sender)
      (current-time stacks-block-height)
      (user-record (map-get? user-clearing-record { user: user }))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    
    (match user-record
      existing-record
      (let
        (
          (event-id (get total-clears existing-record))
          (shame-score (calculate-shame-score amount (get total-clears existing-record)))
          (mass-clear (is-mass-clear amount))
          (last-time (get last-clear-timestamp existing-record))
          (is-panic (is-panic-clear (- current-time last-time)))
        )
        ;; Update clearing record
        (map-set user-clearing-record
          { user: user }
          {
            total-clears: (+ (get total-clears existing-record) u1),
            total-cleared-amount: (+ (get total-cleared-amount existing-record) amount),
            last-clear-timestamp: current-time,
            first-clear-timestamp: (get first-clear-timestamp existing-record),
            largest-single-clear: (if (> amount (get largest-single-clear existing-record)) 
              amount 
              (get largest-single-clear existing-record)
            )
          }
        )
        
        ;; Record the event
        (map-set clearing-events
          { user: user, event-id: event-id }
          {
            amount-cleared: amount,
            timestamp: current-time,
            shame-score: shame-score,
            was-mass-clear: mass-clear
          }
        )
        
        ;; Update shame stats
        (let
          (
            (new-total-clears (+ (get total-clears existing-record) u1))
            (shame-stats (default-to
              { current-shame-level: "none", total-shame-score: u0, mass-clear-count: u0, consecutive-clears: u0, last-shame-level: "none" }
              (map-get? user-shame-stats { user: user })
            ))
          )
          (map-set user-shame-stats
            { user: user }
            {
              current-shame-level: (determine-shame-level new-total-clears),
              total-shame-score: (+ (get total-shame-score shame-stats) shame-score),
              mass-clear-count: (if mass-clear 
                (+ (get mass-clear-count shame-stats) u1) 
                (get mass-clear-count shame-stats)
              ),
              consecutive-clears: (if is-panic 
                (+ (get consecutive-clears shame-stats) u1) 
                u1
              ),
              last-shame-level: (get current-shame-level shame-stats)
            }
          )
        )
        
        ;; Update behavior patterns
        (unwrap-panic (update-behavior-patterns user current-time last-time is-panic))
        
        ;; Update leaderboard
        (let
          (
            (shame-stats (unwrap-panic (map-get? user-shame-stats { user: user })))
          )
          (map-set shame-leaderboard
            { user: user }
            {
              rank-score: (get total-shame-score shame-stats),
              last-updated: current-time
            }
          )
        )
        
        ;; Update global stats
        (var-set global-cleared-count (+ (var-get global-cleared-count) amount))
        (if mass-clear
          (var-set total-shame-events (+ (var-get total-shame-events) u1))
          true
        )
        
        (ok true)
      )
      ;; First clearing event for this user
      (begin
        (map-set user-clearing-record
          { user: user }
          {
            total-clears: u1,
            total-cleared-amount: amount,
            last-clear-timestamp: current-time,
            first-clear-timestamp: current-time,
            largest-single-clear: amount
          }
        )
        
        (map-set clearing-events
          { user: user, event-id: u0 }
          {
            amount-cleared: amount,
            timestamp: current-time,
            shame-score: (calculate-shame-score amount u1),
            was-mass-clear: (is-mass-clear amount)
          }
        )
        
        (map-set user-shame-stats
          { user: user }
          {
            current-shame-level: (determine-shame-level u1),
            total-shame-score: (calculate-shame-score amount u1),
            mass-clear-count: (if (is-mass-clear amount) u1 u0),
            consecutive-clears: u1,
            last-shame-level: "none"
          }
        )
        
        (map-set user-behavior-patterns
          { user: user }
          { average-clear-interval: u0, shortest-interval: u999999, avoidance-score: u0, panic-clear-count: u0 }
        )
        
        (var-set total-participants (+ (var-get total-participants) u1))
        (var-set global-cleared-count (+ (var-get global-cleared-count) amount))
        
        (ok true)
      )
    )
  )
)

(define-public (acknowledge-shame)
  (let
    (
      (user tx-sender)
      (shame-stats (map-get? user-shame-stats { user: user }))
    )
    (asserts! (is-some shame-stats) err-not-found)
    (ok (get total-shame-score (unwrap-panic shame-stats)))
  )
)

(define-public (deactivate-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active false)
    (ok true)
  )
)

(define-public (activate-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active true)
    (ok true)
  )
)

;; read only functions
;;

(define-read-only (get-user-clearing-record (user principal))
  (ok (map-get? user-clearing-record { user: user }))
)

(define-read-only (get-clearing-event (user principal) (event-id uint))
  (ok (map-get? clearing-events { user: user, event-id: event-id }))
)

(define-read-only (get-user-shame-stats (user principal))
  (ok (map-get? user-shame-stats { user: user }))
)

(define-read-only (get-user-behavior-patterns (user principal))
  (ok (map-get? user-behavior-patterns { user: user }))
)

(define-read-only (get-shame-leaderboard-entry (user principal))
  (ok (map-get? shame-leaderboard { user: user }))
)

(define-read-only (get-total-shame-events)
  (ok (var-get total-shame-events))
)

(define-read-only (get-global-cleared-count)
  (ok (var-get global-cleared-count))
)

(define-read-only (get-total-participants)
  (ok (var-get total-participants))
)

(define-read-only (is-contract-active)
  (ok (var-get contract-active))
)

(define-read-only (calculate-user-shame-rank (user principal))
  (match (map-get? user-shame-stats { user: user })
    stats
    (ok (some (get total-shame-score stats)))
    (ok none)
  )
)

