;; title: AquaProve
;; version: 1.0.0
;; summary: Tokenizes water quality data with decentralized oracle verification
;; description: A smart contract for on-chain water purity and source verification

;; traits
;;

;; token definitions
;; NFT representing water quality data records
(define-non-fungible-token water-quality-token uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-oracle-not-registered (err u102))
(define-constant err-data-not-found (err u103))
(define-constant err-already-verified (err u104))
(define-constant err-invalid-purity (err u105))
(define-constant err-invalid-source (err u106))
(define-constant err-insufficient-verifications (err u107))
(define-constant err-token-not-found (err u108))

;; Minimum number of oracle verifications required
(define-constant min-verifications u2)

;; data vars
(define-data-var token-id-nonce uint u0)
(define-data-var oracle-count uint u0)

;; data maps
;; Registered oracles
(define-map oracles
  principal
  {
    name: (string-ascii 50),
    active: bool,
    total-verifications: uint
  }
)

;; Water quality data records
(define-map water-data
  uint
  {
    owner: principal,
    source-location: (string-ascii 100),
    source-type: (string-ascii 50),
    purity-score: uint,
    ph-level: uint,
    contaminants-detected: bool,
    timestamp: uint,
    verification-count: uint,
    is-verified: bool
  }
)

;; Track which oracles have verified which data
(define-map oracle-verifications
  { token-id: uint, oracle: principal }
  bool
)

;; public functions

;; Register a new oracle (owner only)
(define-public (register-oracle (oracle-address principal) (oracle-name (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set oracles oracle-address {
      name: oracle-name,
      active: true,
      total-verifications: u0
    })
    (var-set oracle-count (+ (var-get oracle-count) u1))
    (ok true)
  )
)

;; Deactivate an oracle (owner only)
(define-public (deactivate-oracle (oracle-address principal))
  (let ((oracle-data (unwrap! (map-get? oracles oracle-address) err-oracle-not-registered)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set oracles oracle-address (merge oracle-data { active: false }))
    (ok true)
  )
)

;; Submit water quality data and mint a token
(define-public (submit-water-data
    (source-location (string-ascii 100))
    (source-type (string-ascii 50))
    (purity-score uint)
    (ph-level uint)
    (contaminants-detected bool))
  (let (
    (new-token-id (+ (var-get token-id-nonce) u1))
  )
    ;; Validate purity score (0-100)
    (asserts! (<= purity-score u100) err-invalid-purity)
    ;; Validate pH level (0-14 scaled by 10, so 0-140)
    (asserts! (<= ph-level u140) err-invalid-purity)
    ;; Validate source location is not empty
    (asserts! (> (len source-location) u0) err-invalid-source)

    ;; Mint the NFT
    (try! (nft-mint? water-quality-token new-token-id tx-sender))

    ;; Store the water data
    (map-set water-data new-token-id {
      owner: tx-sender,
      source-location: source-location,
      source-type: source-type,
      purity-score: purity-score,
      ph-level: ph-level,
      contaminants-detected: contaminants-detected,
      timestamp: stacks-block-height,
      verification-count: u0,
      is-verified: false
    })

    ;; Update nonce
    (var-set token-id-nonce new-token-id)

    (ok new-token-id)
  )
)

;; Oracle verifies water quality data
(define-public (verify-water-data (token-id uint))
  (let (
    (oracle-data (unwrap! (map-get? oracles tx-sender) err-oracle-not-registered))
    (data (unwrap! (map-get? water-data token-id) err-data-not-found))
    (already-verified (default-to false (map-get? oracle-verifications { token-id: token-id, oracle: tx-sender })))
  )
    ;; Check oracle is active
    (asserts! (get active oracle-data) err-not-authorized)
    ;; Check this oracle hasn't already verified this data
    (asserts! (not already-verified) err-already-verified)

    ;; Record this oracle's verification
    (map-set oracle-verifications { token-id: token-id, oracle: tx-sender } true)

    ;; Update oracle stats
    (map-set oracles tx-sender (merge oracle-data {
      total-verifications: (+ (get total-verifications oracle-data) u1)
    }))

    ;; Update verification count
    (let ((new-count (+ (get verification-count data) u1)))
      (map-set water-data token-id (merge data {
        verification-count: new-count,
        is-verified: (>= new-count min-verifications)
      }))
      (ok new-count)
    )
  )
)

;; Transfer water quality token
(define-public (transfer-token (token-id uint) (recipient principal))
  (let ((data (unwrap! (map-get? water-data token-id) err-data-not-found)))
    ;; Check sender owns the token
    (asserts! (is-eq (get owner data) tx-sender) err-not-authorized)

    ;; Transfer the NFT
    (try! (nft-transfer? water-quality-token token-id tx-sender recipient))

    ;; Update owner in data map
    (map-set water-data token-id (merge data { owner: recipient }))

    (ok true)
  )
)

;; read only functions

;; Get water quality data by token ID
(define-read-only (get-water-data (token-id uint))
  (map-get? water-data token-id)
)

;; Check if data is verified
(define-read-only (is-data-verified (token-id uint))
  (match (map-get? water-data token-id)
    data (ok (get is-verified data))
    err-data-not-found
  )
)

;; Get oracle information
(define-read-only (get-oracle (oracle-address principal))
  (map-get? oracles oracle-address)
)

;; Check if an oracle has verified specific data
(define-read-only (has-oracle-verified (token-id uint) (oracle-address principal))
  (default-to false (map-get? oracle-verifications { token-id: token-id, oracle: oracle-address }))
)

;; Get total number of tokens minted
(define-read-only (get-total-tokens)
  (var-get token-id-nonce)
)

;; Get total number of registered oracles
(define-read-only (get-oracle-count)
  (var-get oracle-count)
)

;; Get token owner
(define-read-only (get-token-owner (token-id uint))
  (nft-get-owner? water-quality-token token-id)
)

;; Get minimum verifications required
(define-read-only (get-min-verifications)
  min-verifications
)

;; Get purity score for a token
(define-read-only (get-purity-score (token-id uint))
  (match (map-get? water-data token-id)
    data (ok (get purity-score data))
    err-data-not-found
  )
)

;; Check if water is safe (purity >= 80 and no contaminants and verified)
(define-read-only (is-water-safe (token-id uint))
  (match (map-get? water-data token-id)
    data (ok (and
      (>= (get purity-score data) u80)
      (not (get contaminants-detected data))
      (get is-verified data)
    ))
    err-data-not-found
  )
)

;; private functions
;;
