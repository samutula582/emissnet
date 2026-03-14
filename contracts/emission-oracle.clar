;; EmissNet - Industrial Emission Tracking Oracle
;; A decentralized oracle system for tracking industrial emissions data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-facility-exists (err u102))
(define-constant err-facility-not-found (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-oracle-exists (err u105))
(define-constant err-oracle-not-found (err u106))
(define-constant err-threshold-not-set (err u107))
(define-constant err-invalid-timestamp (err u108))
(define-constant err-record-not-found (err u109))
(define-constant err-already-initialized (err u110))

;; Emission types
(define-constant emission-type-co2 u1)
(define-constant emission-type-ch4 u2)
(define-constant emission-type-nox u3)
(define-constant emission-type-pm25 u4)
(define-constant emission-type-pm10 u5)
(define-constant emission-type-so2 u6)
(define-constant emission-type-voc u7)

;; Data Variables
(define-data-var contract-initialized bool false)
(define-data-var facility-count uint u0)
(define-data-var emission-record-count uint u0)
(define-data-var oracle-count uint u0)

;; Data Maps

;; Facility Registry
(define-map facilities
  { facility-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    facility-type: (string-ascii 50),
    operator: principal,
    registered-at: uint,
    active: bool,
    latitude: int,
    longitude: int
  }
)

;; Oracle Authorization
(define-map authorized-oracles
  { oracle-address: principal }
  {
    authorized: bool,
    authorized-at: uint,
    authorized-by: principal,
    total-submissions: uint,
    reputation-score: uint
  }
)

;; Emission Records
(define-map emission-records
  { record-id: uint }
  {
    facility-id: uint,
    emission-type: uint,
    value: uint,
    unit: (string-ascii 20),
    timestamp: uint,
    block-height: uint,
    oracle: principal,
    verified: bool,
    metadata: (string-ascii 200)
  }
)

;; Facility-specific emission tracking
(define-map facility-latest-emission
  { facility-id: uint, emission-type: uint }
  {
    record-id: uint,
    value: uint,
    timestamp: uint
  }
)

;; Emission Thresholds
(define-map emission-thresholds
  { facility-id: uint, emission-type: uint }
  {
    threshold-value: uint,
    alert-enabled: bool,
    set-by: principal,
    set-at: uint
  }
)

;; Threshold Breach Records
(define-map threshold-breaches
  { facility-id: uint, breach-id: uint }
  {
    emission-type: uint,
    breach-value: uint,
    threshold-value: uint,
    timestamp: uint,
    record-id: uint,
    resolved: bool
  }
)

;; Facility breach counter
(define-map facility-breach-count
  { facility-id: uint }
  { count: uint }
)

;; Oracle performance tracking
(define-map oracle-submissions-by-facility
  { oracle: principal, facility-id: uint }
  { submission-count: uint }
)

;; Admin Functions

;; Initialize contract (can only be called once)
(define-public (initialize-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get contract-initialized)) err-already-initialized)
    (var-set contract-initialized true)
    (ok true)
  )
)

;; Register a new facility
(define-public (register-facility
    (name (string-ascii 100))
    (location (string-ascii 200))
    (facility-type (string-ascii 50))
    (operator principal)
    (latitude int)
    (longitude int))
  (let
    (
      (new-facility-id (+ (var-get facility-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-data)
    (asserts! (> (len location) u0) err-invalid-data)
    
    (map-set facilities
      { facility-id: new-facility-id }
      {
        name: name,
        location: location,
        facility-type: facility-type,
        operator: operator,
        registered-at: stacks-block-height,
        active: true,
        latitude: latitude,
        longitude: longitude
      }
    )
    
    (var-set facility-count new-facility-id)
    (ok new-facility-id)
  )
)

;; Authorize an oracle
(define-public (authorize-oracle (oracle-address principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? authorized-oracles { oracle-address: oracle-address })) err-oracle-exists)
    
    (map-set authorized-oracles
      { oracle-address: oracle-address }
      {
        authorized: true,
        authorized-at: stacks-block-height,
        authorized-by: tx-sender,
        total-submissions: u0,
        reputation-score: u100
      }
    )
    
    (var-set oracle-count (+ (var-get oracle-count) u1))
    (ok true)
  )
)

;; Revoke oracle authorization
(define-public (revoke-oracle (oracle-address principal))
  (let
    (
      (oracle-data (unwrap! (map-get? authorized-oracles { oracle-address: oracle-address }) err-oracle-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set authorized-oracles
      { oracle-address: oracle-address }
      (merge oracle-data { authorized: false })
    )
    
    (ok true)
  )
)

;; Set emission threshold for a facility
(define-public (set-emission-threshold
    (facility-id uint)
    (emission-type uint)
    (threshold-value uint)
    (alert-enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? facilities { facility-id: facility-id })) err-facility-not-found)
    (asserts! (and (>= emission-type u1) (<= emission-type u7)) err-invalid-data)
    
    (map-set emission-thresholds
      { facility-id: facility-id, emission-type: emission-type }
      {
        threshold-value: threshold-value,
        alert-enabled: alert-enabled,
        set-by: tx-sender,
        set-at: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Update facility status
(define-public (update-facility-status (facility-id uint) (active bool))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-facility-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set facilities
      { facility-id: facility-id }
      (merge facility { active: active })
    )
    
    (ok true)
  )
)

;; Oracle Functions

;; Submit emission data
(define-public (submit-emission-data
    (facility-id uint)
    (emission-type uint)
    (value uint)
    (unit (string-ascii 20))
    (timestamp uint)
    (metadata (string-ascii 200)))
  (let
    (
      (new-record-id (+ (var-get emission-record-count) u1))
      (oracle-data (unwrap! (map-get? authorized-oracles { oracle-address: tx-sender }) err-not-authorized))
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-facility-not-found))
      (current-submissions (get total-submissions oracle-data))
    )
    (asserts! (get authorized oracle-data) err-not-authorized)
    (asserts! (get active facility) err-facility-not-found)
    (asserts! (and (>= emission-type u1) (<= emission-type u7)) err-invalid-data)
    (asserts! (> value u0) err-invalid-data)
    (asserts! (> timestamp u0) err-invalid-timestamp)
    
    ;; Create emission record
    (map-set emission-records
      { record-id: new-record-id }
      {
        facility-id: facility-id,
        emission-type: emission-type,
        value: value,
        unit: unit,
        timestamp: timestamp,
        block-height: stacks-block-height,
        oracle: tx-sender,
        verified: true,
        metadata: metadata
      }
    )
    
    ;; Update latest emission for facility
    (map-set facility-latest-emission
      { facility-id: facility-id, emission-type: emission-type }
      {
        record-id: new-record-id,
        value: value,
        timestamp: timestamp
      }
    )
    
    ;; Update oracle statistics
    (map-set authorized-oracles
      { oracle-address: tx-sender }
      (merge oracle-data { total-submissions: (+ current-submissions u1) })
    )
    
    ;; Update oracle-facility submission tracking
    (match (map-get? oracle-submissions-by-facility { oracle: tx-sender, facility-id: facility-id })
      existing-data
        (map-set oracle-submissions-by-facility
          { oracle: tx-sender, facility-id: facility-id }
          { submission-count: (+ (get submission-count existing-data) u1) }
        )
      (map-set oracle-submissions-by-facility
        { oracle: tx-sender, facility-id: facility-id }
        { submission-count: u1 }
      )
    )
    
    ;; Check threshold and record breach if necessary
    (match (map-get? emission-thresholds { facility-id: facility-id, emission-type: emission-type })
      threshold-data
        (if (and (get alert-enabled threshold-data) (> value (get threshold-value threshold-data)))
          (begin
            (match (map-get? facility-breach-count { facility-id: facility-id })
              breach-data
                (let
                  (
                    (breach-id (+ (get count breach-data) u1))
                  )
                  (map-set threshold-breaches
                    { facility-id: facility-id, breach-id: breach-id }
                    {
                      emission-type: emission-type,
                      breach-value: value,
                      threshold-value: (get threshold-value threshold-data),
                      timestamp: timestamp,
                      record-id: new-record-id,
                      resolved: false
                    }
                  )
                  (map-set facility-breach-count
                    { facility-id: facility-id }
                    { count: breach-id }
                  )
                )
              (begin
                (map-set threshold-breaches
                  { facility-id: facility-id, breach-id: u1 }
                  {
                    emission-type: emission-type,
                    breach-value: value,
                    threshold-value: (get threshold-value threshold-data),
                    timestamp: timestamp,
                    record-id: new-record-id,
                    resolved: false
                  }
                )
                (map-set facility-breach-count
                  { facility-id: facility-id }
                  { count: u1 }
                )
              )
            )
            true
          )
          true
        )
      true
    )
    
    (var-set emission-record-count new-record-id)
    (ok new-record-id)
  )
)

;; Read-Only Functions

;; Get facility information
(define-read-only (get-facility-info (facility-id uint))
  (ok (map-get? facilities { facility-id: facility-id }))
)

;; Get emission record
(define-read-only (get-emission-record (record-id uint))
  (ok (map-get? emission-records { record-id: record-id }))
)

;; Get latest emission for facility and type
(define-read-only (get-latest-emission (facility-id uint) (emission-type uint))
  (ok (map-get? facility-latest-emission { facility-id: facility-id, emission-type: emission-type }))
)

;; Check if oracle is authorized
(define-read-only (is-authorized-oracle (oracle-address principal))
  (match (map-get? authorized-oracles { oracle-address: oracle-address })
    oracle-data (ok (get authorized oracle-data))
    (ok false)
  )
)

;; Get oracle information
(define-read-only (get-oracle-info (oracle-address principal))
  (ok (map-get? authorized-oracles { oracle-address: oracle-address }))
)

;; Get emission threshold
(define-read-only (get-emission-threshold (facility-id uint) (emission-type uint))
  (ok (map-get? emission-thresholds { facility-id: facility-id, emission-type: emission-type }))
)

;; Check threshold status
(define-read-only (check-threshold-status (facility-id uint) (emission-type uint))
  (let
    (
      (latest-emission (map-get? facility-latest-emission { facility-id: facility-id, emission-type: emission-type }))
      (threshold (map-get? emission-thresholds { facility-id: facility-id, emission-type: emission-type }))
    )
    (match latest-emission
      emission-data
        (match threshold
          threshold-data
            (ok {
              current-value: (get value emission-data),
              threshold-value: (get threshold-value threshold-data),
              exceeds-threshold: (> (get value emission-data) (get threshold-value threshold-data)),
              alert-enabled: (get alert-enabled threshold-data)
            })
          (ok { current-value: u0, threshold-value: u0, exceeds-threshold: false, alert-enabled: false })
        )
      (ok { current-value: u0, threshold-value: u0, exceeds-threshold: false, alert-enabled: false })
    )
  )
)

;; Get threshold breach information
(define-read-only (get-threshold-breach (facility-id uint) (breach-id uint))
  (ok (map-get? threshold-breaches { facility-id: facility-id, breach-id: breach-id }))
)

;; Get total breach count for facility
(define-read-only (get-facility-breach-count (facility-id uint))
  (match (map-get? facility-breach-count { facility-id: facility-id })
    breach-data (ok (get count breach-data))
    (ok u0)
  )
)

;; Get oracle submission count for specific facility
(define-read-only (get-oracle-facility-submissions (oracle principal) (facility-id uint))
  (match (map-get? oracle-submissions-by-facility { oracle: oracle, facility-id: facility-id })
    submission-data (ok (get submission-count submission-data))
    (ok u0)
  )
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-facilities: (var-get facility-count),
    total-records: (var-get emission-record-count),
    total-oracles: (var-get oracle-count),
    initialized: (var-get contract-initialized)
  })
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Check if contract is initialized
(define-read-only (is-contract-initialized)
  (ok (var-get contract-initialized))
)

;; title: emission-oracle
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

