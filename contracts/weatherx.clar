;; WeatherX - Decentralized Weather Data Exchange
;; A marketplace for monetizing verified climate and weather information

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-invalid-price (err u103))
(define-constant err-insufficient-payment (err u104))
(define-constant err-data-not-found (err u105))
(define-constant err-no-access (err u106))
(define-constant err-invalid-quality (err u107))
(define-constant err-insufficient-balance (err u108))
(define-constant err-contract-paused (err u109))
(define-constant err-invalid-coordinates (err u110))
(define-constant err-invalid-weather-data (err u111))

;; Data Variables
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee
(define-data-var total-providers uint u0)
(define-data-var total-data-submissions uint u0)
(define-data-var platform-earnings uint u0)
(define-data-var contract-paused bool false)
(define-data-var minimum-data-price uint u100000) ;; 0.1 STX minimum
(define-data-var maximum-quality-score uint u100)

;; Data Maps

;; Provider registration and profile
(define-map providers
  principal
  {
    registered: bool,
    reputation-score: uint,
    total-submissions: uint,
    total-earnings: uint,
    data-price: uint,
    registration-block: uint
  }
)

;; Weather data records
(define-map weather-data
  uint ;; data-id
  {
    provider: principal,
    timestamp: uint,
    latitude: int,
    longitude: int,
    temperature: int, ;; Celsius * 100
    humidity: uint, ;; percentage
    wind-speed: uint, ;; km/h * 10
    pressure: uint, ;; hPa
    precipitation: uint, ;; mm * 10
    quality-score: uint
  }
)

;; Access control for data purchases
(define-map data-access
  { data-id: uint, consumer: principal }
  { has-access: bool, purchase-block: uint, price-paid: uint }
)

;; Provider earnings tracking
(define-map provider-balances
  principal
  uint
)

;; Data submission tracking per provider
(define-map provider-submissions
  { provider: principal, submission-index: uint }
  uint ;; data-id
)

;; Private Functions

(define-private (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percentage)) u100)
)

(define-private (calculate-provider-payment (amount uint))
  (- amount (calculate-platform-fee amount))
)

(define-private (is-valid-quality-score (score uint))
  (and (>= score u0) (<= score (var-get maximum-quality-score)))
)

(define-private (is-valid-coordinate (coord int))
  (and (>= coord -18000) (<= coord 18000)) ;; -180.00 to 180.00 degrees
)

(define-private (update-provider-reputation (provider principal) (quality-score uint))
  (let
    (
      (provider-info (unwrap! (map-get? providers provider) false))
      (current-reputation (get reputation-score provider-info))
      (total-subs (get total-submissions provider-info))
      (new-reputation (/ (+ (* current-reputation total-subs) quality-score) (+ total-subs u1)))
    )
    (map-set providers
      provider
      (merge provider-info { reputation-score: new-reputation })
    )
    true
  )
)

;; Public Functions - Administrative

(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok true)
  )
)

(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u20) err-invalid-price) ;; Max 20% fee
    (var-set platform-fee-percentage new-fee)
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

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

(define-public (withdraw-platform-earnings)
  (let
    (
      (earnings (var-get platform-earnings))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> earnings u0) err-insufficient-balance)
    (try! (stx-transfer? earnings (as-contract tx-sender) contract-owner))
    (var-set platform-earnings u0)
    (ok earnings)
  )
)

(define-public (update-minimum-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set minimum-data-price new-price)
    (ok true)
  )
)

;; Public Functions - Provider Management

(define-public (register-provider (initial-price uint))
  (let
    (
      (provider tx-sender)
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-none (map-get? providers provider)) err-already-registered)
    (asserts! (>= initial-price (var-get minimum-data-price)) err-invalid-price)
    
    (map-set providers
      provider
      {
        registered: true,
        reputation-score: u50,
        total-submissions: u0,
        total-earnings: u0,
        data-price: initial-price,
        registration-block: stacks-block-height
      }
    )
    (map-set provider-balances provider u0)
    (var-set total-providers (+ (var-get total-providers) u1))
    (ok true)
  )
)

(define-public (submit-weather-data
    (latitude int)
    (longitude int)
    (temperature int)
    (humidity uint)
    (wind-speed uint)
    (pressure uint)
    (precipitation uint)
    (quality-score uint)
  )
  (let
    (
      (provider tx-sender)
      (data-id (+ (var-get total-data-submissions) u1))
      (provider-info (unwrap! (map-get? providers provider) err-not-registered))
      (submission-count (get total-submissions provider-info))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (get registered provider-info) err-not-registered)
    (asserts! (is-valid-coordinate latitude) err-invalid-coordinates)
    (asserts! (is-valid-coordinate longitude) err-invalid-coordinates)
    (asserts! (is-valid-quality-score quality-score) err-invalid-quality)
    (asserts! (<= humidity u100) err-invalid-weather-data)
    
    (map-set weather-data
      data-id
      {
        provider: provider,
        timestamp: stacks-block-height,
        latitude: latitude,
        longitude: longitude,
        temperature: temperature,
        humidity: humidity,
        wind-speed: wind-speed,
        pressure: pressure,
        precipitation: precipitation,
        quality-score: quality-score
      }
    )
    
    (map-set provider-submissions
      { provider: provider, submission-index: submission-count }
      data-id
    )
    
    (map-set providers
      provider
      (merge provider-info { total-submissions: (+ submission-count u1) })
    )
    
    (update-provider-reputation provider quality-score)
    (var-set total-data-submissions data-id)
    (ok data-id)
  )
)

(define-public (set-data-price (new-price uint))
  (let
    (
      (provider tx-sender)
      (provider-info (unwrap! (map-get? providers provider) err-not-registered))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (get registered provider-info) err-not-registered)
    (asserts! (>= new-price (var-get minimum-data-price)) err-invalid-price)
    
    (map-set providers
      provider
      (merge provider-info { data-price: new-price })
    )
    (ok true)
  )
)

(define-public (withdraw-earnings)
  (let
    (
      (provider tx-sender)
      (balance (default-to u0 (map-get? provider-balances provider)))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (> balance u0) err-insufficient-balance)
    
    (try! (as-contract (stx-transfer? balance tx-sender provider)))
    (map-set provider-balances provider u0)
    (ok balance)
  )
)

;; Public Functions - Consumer Actions

(define-public (purchase-data-access (data-id uint) (provider principal))
  (let
    (
      (consumer tx-sender)
      (data-info (unwrap! (map-get? weather-data data-id) err-data-not-found))
      (provider-info (unwrap! (map-get? providers provider) err-not-registered))
      (price (get data-price provider-info))
      (platform-fee (calculate-platform-fee price))
      (provider-payment (calculate-provider-payment price))
      (current-balance (default-to u0 (map-get? provider-balances provider)))
      (current-earnings (get total-earnings provider-info))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-eq (get provider data-info) provider) err-data-not-found)
    
    (try! (stx-transfer? price consumer (as-contract tx-sender)))
    
    (map-set data-access
      { data-id: data-id, consumer: consumer }
      { has-access: true, purchase-block: stacks-block-height, price-paid: price }
    )
    
    (map-set provider-balances provider (+ current-balance provider-payment))
    (map-set providers
      provider
      (merge provider-info { total-earnings: (+ current-earnings provider-payment) })
    )
    (var-set platform-earnings (+ (var-get platform-earnings) platform-fee))
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-weather-data (data-id uint))
  (map-get? weather-data data-id)
)

(define-read-only (get-provider-info (provider principal))
  (map-get? providers provider)
)

(define-read-only (get-provider-reputation (provider principal))
  (match (map-get? providers provider)
    provider-info (ok (get reputation-score provider-info))
    err-not-registered
  )
)

(define-read-only (get-provider-balance (provider principal))
  (ok (default-to u0 (map-get? provider-balances provider)))
)

(define-read-only (get-data-price (provider principal))
  (match (map-get? providers provider)
    provider-info (ok (get data-price provider-info))
    err-not-registered
  )
)

(define-read-only (has-access (data-id uint) (consumer principal))
  (match (map-get? data-access { data-id: data-id, consumer: consumer })
    access-info (ok (get has-access access-info))
    (ok false)
  )
)

(define-read-only (get-total-providers)
  (ok (var-get total-providers))
)

(define-read-only (get-total-submissions)
  (ok (var-get total-data-submissions))
)

(define-read-only (get-platform-stats)
  (ok {
    total-providers: (var-get total-providers),
    total-submissions: (var-get total-data-submissions),
    platform-earnings: (var-get platform-earnings),
    platform-fee: (var-get platform-fee-percentage),
    contract-paused: (var-get contract-paused),
    minimum-price: (var-get minimum-data-price)
  })
)

(define-read-only (get-provider-submission (provider principal) (index uint))
  (map-get? provider-submissions { provider: provider, submission-index: index })
)

(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-platform-fee-percentage)
  (ok (var-get platform-fee-percentage))
)

(define-read-only (get-minimum-data-price)
  (ok (var-get minimum-data-price))
)

;; title: weatherx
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

