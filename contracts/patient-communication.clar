(define-data-var contract-owner principal tx-sender)

(define-map appointments
  { appointment-id: uint }
  {
    patient: principal,
    provider: principal,
    scheduled-time: uint,
    appointment-type: (string-ascii 50),
    status: (string-ascii 20),
    notes: (string-utf8 500)
  }
)

(define-map prescription-refills
  { refill-id: uint }
  {
    patient: principal,
    medication: (string-ascii 100),
    prescribed-by: principal,
    refill-date: uint,
    quantity: uint,
    status: (string-ascii 20)
  }
)

(define-map triage-assessments
  { triage-id: uint }
  {
    patient: principal,
    symptoms: (string-utf8 500),
    severity: (string-ascii 20),
    assessed-by: principal,
    assessment-time: uint,
    recommendation: (string-utf8 300)
  }
)

(define-map satisfaction-ratings
  { rating-id: uint }
  {
    patient: principal,
    service-type: (string-ascii 50),
    rating: uint,
    feedback: (string-utf8 500),
    submitted-at: uint
  }
)

(define-data-var appointment-nonce uint u0)
(define-data-var refill-nonce uint u0)
(define-data-var triage-nonce uint u0)
(define-data-var rating-nonce uint u0)

(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-rating (err u102))

(define-public (schedule-appointment (provider principal) (scheduled-time uint) (appointment-type (string-ascii 50)) (notes (string-utf8 500)))
  (let
    (
      (appointment-id (var-get appointment-nonce))
    )
    (map-set appointments
      { appointment-id: appointment-id }
      {
        patient: tx-sender,
        provider: provider,
        scheduled-time: scheduled-time,
        appointment-type: appointment-type,
        status: "scheduled",
        notes: notes
      }
    )
    (var-set appointment-nonce (+ appointment-id u1))
    (ok appointment-id)
  )
)

(define-public (request-refill (medication (string-ascii 100)) (prescribed-by principal) (quantity uint))
  (let
    (
      (refill-id (var-get refill-nonce))
    )
    (map-set prescription-refills
      { refill-id: refill-id }
      {
        patient: tx-sender,
        medication: medication,
        prescribed-by: prescribed-by,
        refill-date: burn-block-height,
        quantity: quantity,
        status: "pending"
      }
    )
    (var-set refill-nonce (+ refill-id u1))
    (ok refill-id)
  )
)

(define-public (submit-triage (symptoms (string-utf8 500)) (severity (string-ascii 20)))
  (let
    (
      (triage-id (var-get triage-nonce))
    )
    (map-set triage-assessments
      { triage-id: triage-id }
      {
        patient: tx-sender,
        symptoms: symptoms,
        severity: severity,
        assessed-by: (var-get contract-owner),
        assessment-time: burn-block-height,
        recommendation: u"Pending review"
      }
    )
    (var-set triage-nonce (+ triage-id u1))
    (ok triage-id)
  )
)

(define-public (submit-satisfaction-rating (service-type (string-ascii 50)) (rating uint) (feedback (string-utf8 500)))
  (let
    (
      (rating-id (var-get rating-nonce))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (map-set satisfaction-ratings
      { rating-id: rating-id }
      {
        patient: tx-sender,
        service-type: service-type,
        rating: rating,
        feedback: feedback,
        submitted-at: burn-block-height
      }
    )
    (var-set rating-nonce (+ rating-id u1))
    (ok rating-id)
  )
)

(define-public (update-appointment-status (appointment-id uint) (new-status (string-ascii 20)))
  (let
    (
      (appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get patient appointment)) (is-eq tx-sender (get provider appointment))) err-unauthorized)
    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment { status: new-status })
    )
    (ok true)
  )
)

(define-read-only (get-appointment (appointment-id uint))
  (map-get? appointments { appointment-id: appointment-id })
)

(define-read-only (get-refill-request (refill-id uint))
  (map-get? prescription-refills { refill-id: refill-id })
)

(define-read-only (get-triage-assessment (triage-id uint))
  (map-get? triage-assessments { triage-id: triage-id })
)

(define-read-only (get-satisfaction-rating (rating-id uint))
  (map-get? satisfaction-ratings { rating-id: rating-id })
)


;; title: patient-communication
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

