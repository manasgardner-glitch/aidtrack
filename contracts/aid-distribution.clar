;; AidTrack - Humanitarian Aid Distribution Validation System
;; This contract manages aid package registration, distribution center management,
;; allocation tracking, and distribution verification for humanitarian logistics.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-insufficient-quantity (err u104))
(define-constant err-center-inactive (err u105))
(define-constant err-aid-not-allocated (err u106))
(define-constant err-already-distributed (err u107))
(define-constant err-expired (err u108))
(define-constant err-invalid-quantity (err u109))

;; Data Variables
(define-data-var aid-package-nonce uint u0)
(define-data-var distribution-center-nonce uint u0)
(define-data-var allocation-nonce uint u0)
(define-data-var distribution-nonce uint u0)

;; Aid Package Status
(define-constant status-registered u1)
(define-constant status-allocated u2)
(define-constant status-distributed u3)
(define-constant status-consumed u4)

;; Data Maps

;; Aid Package: Stores information about aid packages
(define-map aid-packages
  { aid-id: uint }
  {
    donor: principal,
    aid-type: (string-ascii 50),
    quantity: uint,
    unit: (string-ascii 20),
    expiry-date: uint,
    status: uint,
    created-at: uint
  }
)

;; Distribution Centers: Registry of authorized distribution centers
(define-map distribution-centers
  { center-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 100),
    manager: principal,
    capacity: uint,
    active: bool,
    registered-at: uint
  }
)

;; Allocations: Maps aid packages to distribution centers
(define-map allocations
  { allocation-id: uint }
  {
    aid-id: uint,
    center-id: uint,
    quantity-allocated: uint,
    allocated-by: principal,
    allocated-at: uint
  }
)

;; Distributions: Records of aid distributed to beneficiaries
(define-map distributions
  { distribution-id: uint }
  {
    allocation-id: uint,
    aid-id: uint,
    center-id: uint,
    beneficiary-id: (string-ascii 100),
    quantity-distributed: uint,
    distributed-by: principal,
    distributed-at: uint,
    verification-hash: (string-ascii 64)
  }
)

;; Beneficiary Aid History: Track aid received by beneficiaries
(define-map beneficiary-aid-history
  { beneficiary-id: (string-ascii 100), aid-id: uint }
  {
    total-received: uint,
    last-distribution-id: uint,
    last-received-at: uint
  }
)

;; Center Inventory: Track aid inventory at distribution centers
(define-map center-inventory
  { center-id: uint, aid-id: uint }
  {
    available-quantity: uint,
    distributed-quantity: uint,
    last-updated: uint
  }
)

;; Read-only functions

(define-read-only (get-aid-package (aid-id uint))
  (map-get? aid-packages { aid-id: aid-id })
)

(define-read-only (get-distribution-center (center-id uint))
  (map-get? distribution-centers { center-id: center-id })
)

(define-read-only (get-allocation (allocation-id uint))
  (map-get? allocations { allocation-id: allocation-id })
)

(define-read-only (get-distribution (distribution-id uint))
  (map-get? distributions { distribution-id: distribution-id })
)

(define-read-only (get-beneficiary-aid (beneficiary-id (string-ascii 100)) (aid-id uint))
  (map-get? beneficiary-aid-history { beneficiary-id: beneficiary-id, aid-id: aid-id })
)

(define-read-only (get-center-inventory (center-id uint) (aid-id uint))
  (map-get? center-inventory { center-id: center-id, aid-id: aid-id })
)

(define-read-only (get-aid-package-nonce)
  (ok (var-get aid-package-nonce))
)

(define-read-only (get-distribution-center-nonce)
  (ok (var-get distribution-center-nonce))
)

(define-read-only (get-allocation-nonce)
  (ok (var-get allocation-nonce))
)

(define-read-only (get-distribution-nonce)
  (ok (var-get distribution-nonce))
)

;; Private functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Public functions

;; Register a new aid package
(define-public (register-aid-package 
    (aid-type (string-ascii 50))
    (quantity uint)
    (unit (string-ascii 20))
    (expiry-date uint))
  (let
    (
      (new-aid-id (+ (var-get aid-package-nonce) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (> expiry-date stacks-block-height) err-expired)
    
    (map-set aid-packages
      { aid-id: new-aid-id }
      {
        donor: tx-sender,
        aid-type: aid-type,
        quantity: quantity,
        unit: unit,
        expiry-date: expiry-date,
        status: status-registered,
        created-at: stacks-block-height
      }
    )
    (var-set aid-package-nonce new-aid-id)
    (ok new-aid-id)
  )
)

;; Register a new distribution center
(define-public (register-distribution-center
    (name (string-ascii 100))
    (location (string-ascii 100))
    (manager principal)
    (capacity uint))
  (let
    (
      (new-center-id (+ (var-get distribution-center-nonce) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> capacity u0) err-invalid-quantity)
    
    (map-set distribution-centers
      { center-id: new-center-id }
      {
        name: name,
        location: location,
        manager: manager,
        capacity: capacity,
        active: true,
        registered-at: stacks-block-height
      }
    )
    (var-set distribution-center-nonce new-center-id)
    (ok new-center-id)
  )
)

;; Update distribution center status
(define-public (update-center-status (center-id uint) (active bool))
  (let
    (
      (center (unwrap! (map-get? distribution-centers { center-id: center-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set distribution-centers
      { center-id: center-id }
      (merge center { active: active })
    )
    (ok true)
  )
)

;; Allocate aid package to a distribution center
(define-public (allocate-aid
    (aid-id uint)
    (center-id uint)
    (quantity-allocated uint))
  (let
    (
      (aid (unwrap! (map-get? aid-packages { aid-id: aid-id }) err-not-found))
      (center (unwrap! (map-get? distribution-centers { center-id: center-id }) err-not-found))
      (new-allocation-id (+ (var-get allocation-nonce) u1))
      (current-inventory (default-to 
        { available-quantity: u0, distributed-quantity: u0, last-updated: u0 }
        (map-get? center-inventory { center-id: center-id, aid-id: aid-id })
      ))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (get active center) err-center-inactive)
    (asserts! (>= (get quantity aid) quantity-allocated) err-insufficient-quantity)
    (asserts! (> quantity-allocated u0) err-invalid-quantity)
    (asserts! (> (get expiry-date aid) stacks-block-height) err-expired)
    
    ;; Create allocation record
    (map-set allocations
      { allocation-id: new-allocation-id }
      {
        aid-id: aid-id,
        center-id: center-id,
        quantity-allocated: quantity-allocated,
        allocated-by: tx-sender,
        allocated-at: stacks-block-height
      }
    )
    
    ;; Update center inventory
    (map-set center-inventory
      { center-id: center-id, aid-id: aid-id }
      {
        available-quantity: (+ (get available-quantity current-inventory) quantity-allocated),
        distributed-quantity: (get distributed-quantity current-inventory),
        last-updated: stacks-block-height
      }
    )
    
    ;; Update aid package status
    (map-set aid-packages
      { aid-id: aid-id }
      (merge aid { status: status-allocated })
    )
    
    (var-set allocation-nonce new-allocation-id)
    (ok new-allocation-id)
  )
)

;; Distribute aid to a beneficiary
(define-public (distribute-aid
    (allocation-id uint)
    (beneficiary-id (string-ascii 100))
    (quantity-distributed uint)
    (verification-hash (string-ascii 64)))
  (let
    (
      (allocation (unwrap! (map-get? allocations { allocation-id: allocation-id }) err-not-found))
      (aid-id (get aid-id allocation))
      (center-id (get center-id allocation))
      (aid (unwrap! (map-get? aid-packages { aid-id: aid-id }) err-not-found))
      (center (unwrap! (map-get? distribution-centers { center-id: center-id }) err-not-found))
      (inventory (unwrap! (map-get? center-inventory { center-id: center-id, aid-id: aid-id }) err-aid-not-allocated))
      (new-distribution-id (+ (var-get distribution-nonce) u1))
      (beneficiary-history (default-to
        { total-received: u0, last-distribution-id: u0, last-received-at: u0 }
        (map-get? beneficiary-aid-history { beneficiary-id: beneficiary-id, aid-id: aid-id })
      ))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get manager center))) err-owner-only)
    (asserts! (get active center) err-center-inactive)
    (asserts! (>= (get available-quantity inventory) quantity-distributed) err-insufficient-quantity)
    (asserts! (> quantity-distributed u0) err-invalid-quantity)
    (asserts! (> (get expiry-date aid) stacks-block-height) err-expired)
    
    ;; Create distribution record
    (map-set distributions
      { distribution-id: new-distribution-id }
      {
        allocation-id: allocation-id,
        aid-id: aid-id,
        center-id: center-id,
        beneficiary-id: beneficiary-id,
        quantity-distributed: quantity-distributed,
        distributed-by: tx-sender,
        distributed-at: stacks-block-height,
        verification-hash: verification-hash
      }
    )
    
    ;; Update center inventory
    (map-set center-inventory
      { center-id: center-id, aid-id: aid-id }
      {
        available-quantity: (- (get available-quantity inventory) quantity-distributed),
        distributed-quantity: (+ (get distributed-quantity inventory) quantity-distributed),
        last-updated: stacks-block-height
      }
    )
    
    ;; Update beneficiary history
    (map-set beneficiary-aid-history
      { beneficiary-id: beneficiary-id, aid-id: aid-id }
      {
        total-received: (+ (get total-received beneficiary-history) quantity-distributed),
        last-distribution-id: new-distribution-id,
        last-received-at: stacks-block-height
      }
    )
    
    ;; Update aid package status
    (map-set aid-packages
      { aid-id: aid-id }
      (merge aid { status: status-distributed })
    )
    
    (var-set distribution-nonce new-distribution-id)
    (ok new-distribution-id)
  )
)

;; Mark aid package as fully consumed
(define-public (mark-aid-consumed (aid-id uint))
  (let
    (
      (aid (unwrap! (map-get? aid-packages { aid-id: aid-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-eq (get status aid) status-distributed) err-invalid-status)
    
    (map-set aid-packages
      { aid-id: aid-id }
      (merge aid { status: status-consumed })
    )
    (ok true)
  )
)

;; Verify a distribution event
(define-read-only (verify-distribution
    (distribution-id uint)
    (expected-beneficiary (string-ascii 100))
    (expected-verification-hash (string-ascii 64)))
  (let
    (
      (distribution (unwrap! (map-get? distributions { distribution-id: distribution-id }) err-not-found))
    )
    (ok (and
      (is-eq (get beneficiary-id distribution) expected-beneficiary)
      (is-eq (get verification-hash distribution) expected-verification-hash)
    ))
  )
)

;; Get total distributed quantity for an aid package
(define-read-only (get-total-distributed (aid-id uint))
  (ok u0) ;; Simplified - in production would iterate through all distributions
)

;; Check if aid is expired
(define-read-only (is-aid-expired (aid-id uint))
  (let
    (
      (aid (unwrap! (map-get? aid-packages { aid-id: aid-id }) err-not-found))
    )
    (ok (>= stacks-block-height (get expiry-date aid)))
  )
)

;; title: aid-distribution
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

