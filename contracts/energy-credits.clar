;; Community Renewable Energy Credits Smart Contract
;; Tracks contributions and consumption of shared clean energy within communities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-insufficient-pool (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-not-active (err u106))
(define-constant err-invalid-source (err u107))
(define-constant err-contract-paused (err u108))
(define-constant err-zero-transfer (err u109))
(define-constant err-self-transfer (err u110))

;; Default configuration values
(define-constant default-credits-per-kwh u100)
(define-constant min-contribution u1)
(define-constant min-consumption u1)

;; Data Variables
(define-data-var total-energy-pool uint u0)
(define-data-var total-energy-contributed uint u0)
(define-data-var total-energy-consumed uint u0)
(define-data-var total-producers uint u0)
(define-data-var total-consumers uint u0)
(define-data-var credits-per-kwh uint default-credits-per-kwh)
(define-data-var min-contribution-amount uint min-contribution)
(define-data-var min-consumption-amount uint min-consumption)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map energy-producers
  principal
  {
    source-type: (string-ascii 20),
    total-contributed: uint,
    credit-balance: uint,
    capacity: uint,
    registered-at: uint,
    is-active: bool
  }
)

(define-map energy-consumers
  principal
  {
    total-consumed: uint,
    total-credits-spent: uint,
    registered-at: uint,
    is-active: bool
  }
)

(define-map contribution-history
  { producer: principal, contribution-id: uint }
  {
    amount: uint,
    credits-earned: uint,
    timestamp: uint
  }
)

(define-map consumption-history
  { consumer: principal, consumption-id: uint }
  {
    amount: uint,
    credits-spent: uint,
    timestamp: uint
  }
)

(define-map producer-contribution-count principal uint)
(define-map consumer-consumption-count principal uint)
(define-map credit-transfers 
  { from: principal, to: principal, transfer-id: uint }
  {
    amount: uint,
    timestamp: uint
  }
)
(define-map transfer-count principal uint)

;; Private Functions
(define-private (calculate-credits (energy-kwh uint))
  (* energy-kwh (var-get credits-per-kwh))
)

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (get-block-height-value)
  stacks-block-height
)

;; Read-only Functions
(define-read-only (get-producer-info (producer principal))
  (map-get? energy-producers producer)
)

(define-read-only (get-consumer-info (consumer principal))
  (map-get? energy-consumers consumer)
)

(define-read-only (get-total-energy-pool)
  (ok (var-get total-energy-pool))
)

(define-read-only (get-total-energy-contributed)
  (ok (var-get total-energy-contributed))
)

(define-read-only (get-total-energy-consumed)
  (ok (var-get total-energy-consumed))
)

(define-read-only (get-total-producers)
  (ok (var-get total-producers))
)

(define-read-only (get-total-consumers)
  (ok (var-get total-consumers))
)

(define-read-only (get-credits-per-kwh)
  (ok (var-get credits-per-kwh))
)

(define-read-only (get-producer-credit-balance (producer principal))
  (match (map-get? energy-producers producer)
    producer-data (ok (get credit-balance producer-data))
    err-not-found
  )
)

(define-read-only (get-contribution-details (producer principal) (contribution-id uint))
  (map-get? contribution-history { producer: producer, contribution-id: contribution-id })
)

(define-read-only (get-consumption-details (consumer principal) (consumption-id uint))
  (map-get? consumption-history { consumer: consumer, consumption-id: consumption-id })
)

(define-read-only (get-producer-contribution-count (producer principal))
  (default-to u0 (map-get? producer-contribution-count producer))
)

(define-read-only (get-consumer-consumption-count (consumer principal))
  (default-to u0 (map-get? consumer-consumption-count consumer))
)

(define-read-only (is-producer-registered (producer principal))
  (is-some (map-get? energy-producers producer))
)

(define-read-only (is-consumer-registered (consumer principal))
  (is-some (map-get? energy-consumers consumer))
)

(define-read-only (get-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-min-contribution-amount)
  (ok (var-get min-contribution-amount))
)

(define-read-only (get-min-consumption-amount)
  (ok (var-get min-consumption-amount))
)

(define-read-only (get-transfer-details (from principal) (to principal) (transfer-id uint))
  (map-get? credit-transfers { from: from, to: to, transfer-id: transfer-id })
)

(define-read-only (get-transfer-count (sender principal))
  (default-to u0 (map-get? transfer-count sender))
)

;; Public Functions
(define-public (register-producer (source-type (string-ascii 20)) (capacity uint))
  (let
    (
      (caller tx-sender)
      (current-height (get-block-height-value))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-none (map-get? energy-producers caller)) err-already-registered)
    (asserts! (> capacity u0) err-invalid-amount)
    (asserts! (or 
      (is-eq source-type "solar")
      (is-eq source-type "wind")
      (is-eq source-type "hydro")
      (is-eq source-type "geothermal")
      (is-eq source-type "biomass")
    ) err-invalid-source)
    
    (map-set energy-producers
      caller
      {
        source-type: source-type,
        total-contributed: u0,
        credit-balance: u0,
        capacity: capacity,
        registered-at: current-height,
        is-active: true
      }
    )
    (var-set total-producers (+ (var-get total-producers) u1))
    (ok true)
  )
)

(define-public (register-consumer)
  (let
    (
      (caller tx-sender)
      (current-height (get-block-height-value))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-none (map-get? energy-consumers caller)) err-already-registered)
    
    (map-set energy-consumers
      caller
      {
        total-consumed: u0,
        total-credits-spent: u0,
        registered-at: current-height,
        is-active: true
      }
    )
    (var-set total-consumers (+ (var-get total-consumers) u1))
    (ok true)
  )
)

(define-public (contribute-energy (amount uint))
  (let
    (
      (caller tx-sender)
      (producer-data (unwrap! (map-get? energy-producers caller) err-not-found))
      (credits-earned (calculate-credits amount))
      (current-height (get-block-height-value))
      (contribution-id (get-producer-contribution-count caller))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (get is-active producer-data) err-not-active)
    (asserts! (>= amount (var-get min-contribution-amount)) err-invalid-amount)
    
    ;; Update producer data
    (map-set energy-producers
      caller
      (merge producer-data
        {
          total-contributed: (+ (get total-contributed producer-data) amount),
          credit-balance: (+ (get credit-balance producer-data) credits-earned)
        }
      )
    )
    
    ;; Record contribution history
    (map-set contribution-history
      { producer: caller, contribution-id: contribution-id }
      {
        amount: amount,
        credits-earned: credits-earned,
        timestamp: current-height
      }
    )
    
    ;; Update contribution count
    (map-set producer-contribution-count caller (+ contribution-id u1))
    
    ;; Update global variables
    (var-set total-energy-pool (+ (var-get total-energy-pool) amount))
    (var-set total-energy-contributed (+ (var-get total-energy-contributed) amount))
    
    (ok credits-earned)
  )
)

(define-public (consume-energy (amount uint))
  (let
    (
      (caller tx-sender)
      (consumer-data (unwrap! (map-get? energy-consumers caller) err-not-found))
      (producer-data (map-get? energy-producers caller))
      (credits-required (calculate-credits amount))
      (current-height (get-block-height-value))
      (consumption-id (get-consumer-consumption-count caller))
      (current-credit-balance 
        (if (is-some producer-data)
          (get credit-balance (unwrap-panic producer-data))
          u0
        )
      )
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (get is-active consumer-data) err-not-active)
    (asserts! (>= amount (var-get min-consumption-amount)) err-invalid-amount)
    (asserts! (>= (var-get total-energy-pool) amount) err-insufficient-pool)
    (asserts! (>= current-credit-balance credits-required) err-insufficient-balance)
    
    ;; Update consumer data
    (map-set energy-consumers
      caller
      (merge consumer-data
        {
          total-consumed: (+ (get total-consumed consumer-data) amount),
          total-credits-spent: (+ (get total-credits-spent consumer-data) credits-required)
        }
      )
    )
    
    ;; Update producer credit balance if applicable
    (if (is-some producer-data)
      (map-set energy-producers
        caller
        (merge (unwrap-panic producer-data)
          {
            credit-balance: (- current-credit-balance credits-required)
          }
        )
      )
      true
    )
    
    ;; Record consumption history
    (map-set consumption-history
      { consumer: caller, consumption-id: consumption-id }
      {
        amount: amount,
        credits-spent: credits-required,
        timestamp: current-height
      }
    )
    
    ;; Update consumption count
    (map-set consumer-consumption-count caller (+ consumption-id u1))
    
    ;; Update global variables
    (var-set total-energy-pool (- (var-get total-energy-pool) amount))
    (var-set total-energy-consumed (+ (var-get total-energy-consumed) amount))
    
    (ok credits-required)
  )
)

(define-public (transfer-credits (recipient principal) (amount uint))
  (let
    (
      (caller tx-sender)
      (sender-producer-data (unwrap! (map-get? energy-producers caller) err-not-found))
      (recipient-producer-data (map-get? energy-producers recipient))
      (current-height (get-block-height-value))
      (transfer-id (get-transfer-count caller))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (not (is-eq caller recipient)) err-self-transfer)
    (asserts! (> amount u0) err-zero-transfer)
    (asserts! (get is-active sender-producer-data) err-not-active)
    (asserts! (>= (get credit-balance sender-producer-data) amount) err-insufficient-balance)
    
    ;; Deduct from sender
    (map-set energy-producers
      caller
      (merge sender-producer-data
        {
          credit-balance: (- (get credit-balance sender-producer-data) amount)
        }
      )
    )
    
    ;; Add to recipient if they are a producer
    (if (is-some recipient-producer-data)
      (let
        (
          (recipient-data (unwrap-panic recipient-producer-data))
        )
        (asserts! (get is-active recipient-data) err-not-active)
        (map-set energy-producers
          recipient
          (merge recipient-data
            {
              credit-balance: (+ (get credit-balance recipient-data) amount)
            }
          )
        )
      )
      ;; If recipient is not a producer, register them as one with received credits
      (map-set energy-producers
        recipient
        {
          source-type: "recipient",
          total-contributed: u0,
          credit-balance: amount,
          capacity: u0,
          registered-at: current-height,
          is-active: true
        }
      )
    )
    
    ;; Record transfer
    (map-set credit-transfers
      { from: caller, to: recipient, transfer-id: transfer-id }
      {
        amount: amount,
        timestamp: current-height
      }
    )
    
    ;; Update transfer count
    (map-set transfer-count caller (+ transfer-id u1))
    
    (ok true)
  )
)

(define-public (deactivate-producer)
  (let
    (
      (caller tx-sender)
      (producer-data (unwrap! (map-get? energy-producers caller) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (get is-active producer-data) err-not-active)
    
    (map-set energy-producers
      caller
      (merge producer-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-producer)
  (let
    (
      (caller tx-sender)
      (producer-data (unwrap! (map-get? energy-producers caller) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (not (get is-active producer-data)) err-not-active)
    
    (map-set energy-producers
      caller
      (merge producer-data { is-active: true })
    )
    (ok true)
  )
)

(define-public (deactivate-consumer)
  (let
    (
      (caller tx-sender)
      (consumer-data (unwrap! (map-get? energy-consumers caller) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (get is-active consumer-data) err-not-active)
    
    (map-set energy-consumers
      caller
      (merge consumer-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-consumer)
  (let
    (
      (caller tx-sender)
      (consumer-data (unwrap! (map-get? energy-consumers caller) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (not (get is-active consumer-data)) err-not-active)
    
    (map-set energy-consumers
      caller
      (merge consumer-data { is-active: true })
    )
    (ok true)
  )
)

;; Administrative Functions
(define-public (set-credits-per-kwh (new-rate uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> new-rate u0) err-invalid-amount)
    (var-set credits-per-kwh new-rate)
    (ok true)
  )
)

(define-public (set-min-contribution-amount (new-amount uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> new-amount u0) err-invalid-amount)
    (var-set min-contribution-amount new-amount)
    (ok true)
  )
)

(define-public (set-min-consumption-amount (new-amount uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> new-amount u0) err-invalid-amount)
    (var-set min-consumption-amount new-amount)
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (resume-contract)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (var-get contract-paused) err-not-active)
    (var-set contract-paused false)
    (ok true)
  )
)

(define-public (emergency-deactivate-producer (producer principal))
  (let
    (
      (producer-data (unwrap! (map-get? energy-producers producer) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (get is-active producer-data) err-not-active)
    
    (map-set energy-producers
      producer
      (merge producer-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (emergency-deactivate-consumer (consumer principal))
  (let
    (
      (consumer-data (unwrap! (map-get? energy-consumers consumer) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (get is-active consumer-data) err-not-active)
    
    (map-set energy-consumers
      consumer
      (merge consumer-data { is-active: false })
    )
    (ok true)
  )
)

;; title: energy-credits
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

