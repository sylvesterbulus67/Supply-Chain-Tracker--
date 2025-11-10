(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-participant (err u105))
(define-constant err-inspection-failed (err u106))
(define-constant err-inspection-pending (err u107))
(define-constant err-recall-active (err u108))
(define-constant err-recall-not-found (err u109))
(define-constant err-invalid-timeframe (err u110))
(define-constant err-no-metrics-data (err u111))
(define-constant err-condition-violation (err u112))
(define-constant err-invalid-reading (err u113))
(define-constant err-no-threshold-set (err u114))

(define-data-var next-product-id uint u1)
(define-data-var next-shipment-id uint u1)

(define-map products
  { product-id: uint }
  {
    name: (string-ascii 50),
    manufacturer: principal,
    created-at: uint,
    current-owner: principal,
    status: (string-ascii 20)
  }
)

(define-map shipments
  { shipment-id: uint }
  {
    product-id: uint,
    from: principal,
    to: principal,
    carrier: principal,
    status: (string-ascii 20),
    created-at: uint,
    delivered-at: (optional uint)
  }
)

(define-map product-hashes
  { product-id: uint }
  {
    hash: (buff 32),
    updated-at: uint,
    updated-by: principal
  }
)

(define-map authorized-participants
  { participant: principal }
  { role: (string-ascii 20) }
)

(define-map product-history
  { product-id: uint, event-id: uint }
  {
    event-type: (string-ascii 30),
    actor: principal,
    timestamp: uint,
    details: (string-ascii 100)
  }
)

(define-map quality-inspections
  { inspection-id: uint }
  {
    product-id: uint,
    inspector: principal,
    inspection-type: (string-ascii 30),
    status: (string-ascii 20),
    score: uint,
    notes: (string-ascii 200),
    timestamp: uint
  }
)

(define-map product-recalls
  { recall-id: uint }
  {
    product-id: uint,
    initiator: principal,
    reason: (string-ascii 100),
    severity: (string-ascii 20),
    status: (string-ascii 20),
    created-at: uint,
    resolved-at: (optional uint)
  }
)

(define-map recall-responses
  { recall-id: uint, participant: principal }
  {
    response-type: (string-ascii 20),
    timestamp: uint,
    notes: (string-ascii 100)
  }
)

(define-map participant-metrics
  { participant: principal }
  {
    products-created: uint,
    shipments-handled: uint,
    deliveries-completed: uint,
    average-delivery-time: uint,
    quality-score: uint,
    total-inspections: uint,
    recalls-initiated: uint
  }
)

(define-map time-period-metrics
  { period-start: uint, period-end: uint }
  {
    products-created: uint,
    shipments-completed: uint,
    average-transit-time: uint,
    on-time-delivery-rate: uint,
    quality-pass-rate: uint,
    total-recalls: uint
  }
)

(define-map condition-thresholds
  { shipment-id: uint }
  {
    min-temperature: uint,
    max-temperature: uint,
    min-humidity: uint,
    max-humidity: uint,
    max-pressure: uint,
    monitor-enabled: bool
  }
)

(define-map condition-readings
  { reading-id: uint }
  {
    shipment-id: uint,
    temperature: uint,
    humidity: uint,
    pressure: uint,
    recorded-by: principal,
    timestamp: uint,
    location: (string-ascii 50),
    within-threshold: bool
  }
)

(define-map shipment-condition-status
  { shipment-id: uint }
  {
    total-readings: uint,
    violations-count: uint,
    last-reading-id: uint,
    compliance-status: (string-ascii 20)
  }
)

(define-data-var next-event-id uint u1)
(define-data-var next-inspection-id uint u1)
(define-data-var next-recall-id uint u1)
(define-data-var total-products-created uint u0)
(define-data-var total-shipments-created uint u0)
(define-data-var total-deliveries-completed uint u0)
(define-data-var next-condition-reading-id uint u1)

(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-product-hash (product-id uint))
  (map-get? product-hashes { product-id: product-id })
)

(define-read-only (get-participant-role (participant principal))
  (map-get? authorized-participants { participant: participant })
)

(define-read-only (get-product-event (product-id uint) (event-id uint))
  (map-get? product-history { product-id: product-id, event-id: event-id })
)

(define-read-only (get-inspection (inspection-id uint))
  (map-get? quality-inspections { inspection-id: inspection-id })
)

(define-read-only (get-next-product-id)
  (var-get next-product-id)
)

(define-read-only (get-next-shipment-id)
  (var-get next-shipment-id)
)

(define-read-only (get-next-inspection-id)
  (var-get next-inspection-id)
)

(define-read-only (get-recall (recall-id uint))
  (map-get? product-recalls { recall-id: recall-id })
)

(define-read-only (get-recall-response (recall-id uint) (participant principal))
  (map-get? recall-responses { recall-id: recall-id, participant: participant })
)

(define-read-only (get-next-recall-id)
  (var-get next-recall-id)
)

(define-read-only (get-participant-metrics (participant principal))
  (map-get? participant-metrics { participant: participant })
)

(define-read-only (get-period-metrics (period-start uint) (period-end uint))
  (map-get? time-period-metrics { period-start: period-start, period-end: period-end })
)

(define-read-only (get-supply-chain-overview)
  (ok {
    total-products: (var-get total-products-created),
    total-shipments: (var-get total-shipments-created),
    total-deliveries: (var-get total-deliveries-completed),
    next-product-id: (var-get next-product-id),
    next-shipment-id: (var-get next-shipment-id)
  })
)

(define-read-only (get-condition-threshold (shipment-id uint))
  (map-get? condition-thresholds { shipment-id: shipment-id })
)

(define-read-only (get-condition-reading (reading-id uint))
  (map-get? condition-readings { reading-id: reading-id })
)

(define-read-only (get-shipment-condition-status (shipment-id uint))
  (map-get? shipment-condition-status { shipment-id: shipment-id })
)

(define-public (set-product-hash (product-id uint) (hash (buff 32)))
  (let
    (
      (product (unwrap! (get-product product-id) err-not-found))
      (sender-role (get-participant-role tx-sender))
    )
    (asserts! (is-some sender-role) err-unauthorized)
    (asserts! (or
      (is-eq (get manufacturer product) tx-sender)
      (is-eq (get role (unwrap-panic sender-role)) "admin")
    ) err-unauthorized)
    (map-set product-hashes
      { product-id: product-id }
      {
        hash: hash,
        updated-at: stacks-block-height,
        updated-by: tx-sender
      }
    )
    (unwrap-panic (add-product-event product-id "hash-updated" tx-sender "Metadata hash updated"))
    (ok true)
  )
)

(define-read-only (verify-product-hash (product-id uint) (hash (buff 32)))
  (let
    (
      (stored (get-product-hash product-id))
    )
    (match stored
      data (is-eq (get hash data) hash)
      false
    )
  )
)

(define-public (authorize-participant (participant principal) (role (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-participants
      { participant: participant }
      { role: role }
    ))
  )
)

(define-public (create-product (name (string-ascii 50)))
  (let
    (
      (product-id (var-get next-product-id))
      (participant-role (get-participant-role tx-sender))
    )
    (asserts! (is-some participant-role) err-unauthorized)
    (asserts! (is-eq (get role (unwrap-panic participant-role)) "manufacturer") err-unauthorized)
    
    (map-set products
      { product-id: product-id }
      {
        name: name,
        manufacturer: tx-sender,
        created-at: stacks-block-height,
        current-owner: tx-sender,
        status: "manufactured"
      }
    )
    
    (unwrap-panic (add-product-event product-id "manufactured" tx-sender "Product created"))
    (unwrap-panic (update-participant-metrics tx-sender "product-created"))
    (var-set total-products-created (+ (var-get total-products-created) u1))
    (var-set next-product-id (+ product-id u1))
    (ok product-id)
  )
)

(define-public (create-shipment (product-id uint) (to principal) (carrier principal))
  (let
    (
      (shipment-id (var-get next-shipment-id))
      (product (unwrap! (get-product product-id) err-not-found))
      (sender-role (get-participant-role tx-sender))
      (carrier-role (get-participant-role carrier))
      (recipient-role (get-participant-role to))
    )
    (asserts! (is-some sender-role) err-unauthorized)
    (asserts! (is-some carrier-role) err-unauthorized)
    (asserts! (is-some recipient-role) err-unauthorized)
    (asserts! (is-eq (get current-owner product) tx-sender) err-unauthorized)
    (asserts! (is-eq (get role (unwrap-panic carrier-role)) "carrier") err-invalid-participant)
    
    (map-set shipments
      { shipment-id: shipment-id }
      {
        product-id: product-id,
        from: tx-sender,
        to: to,
        carrier: carrier,
        status: "in-transit",
        created-at: stacks-block-height,
        delivered-at: none
      }
    )
    
    (map-set products
      { product-id: product-id }
      (merge product { status: "in-transit" })
    )
    
    (unwrap-panic (add-product-event product-id "shipped" tx-sender "Product shipped"))
    (unwrap-panic (update-participant-metrics carrier "shipment-handled"))
    (var-set total-shipments-created (+ (var-get total-shipments-created) u1))
    (var-set next-shipment-id (+ shipment-id u1))
    (ok shipment-id)
  )
)

(define-public (update-shipment-status (shipment-id uint) (new-status (string-ascii 20)))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (carrier-role (get-participant-role tx-sender))
    )
    (asserts! (is-some carrier-role) err-unauthorized)
    (asserts! (is-eq (get role (unwrap-panic carrier-role)) "carrier") err-unauthorized)
    (asserts! (is-eq (get carrier shipment) tx-sender) err-unauthorized)
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { status: new-status })
    )
    
    (unwrap-panic (add-product-event 
      (get product-id shipment) 
      "status-updated" 
      tx-sender 
      new-status
    ))
    (ok true)
  )
)

(define-public (deliver-shipment (shipment-id uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (product (unwrap! (get-product (get product-id shipment)) err-not-found))
      (carrier-role (get-participant-role tx-sender))
    )
    (asserts! (is-some carrier-role) err-unauthorized)
    (asserts! (is-eq (get role (unwrap-panic carrier-role)) "carrier") err-unauthorized)
    (asserts! (is-eq (get carrier shipment) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status shipment) "in-transit") err-invalid-status)
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { 
        status: "delivered",
        delivered-at: (some stacks-block-height)
      })
    )
    
    (map-set products
      { product-id: (get product-id shipment) }
      (merge product { 
        current-owner: (get to shipment),
        status: "delivered"
      })
    )
    
    (unwrap-panic (add-product-event 
      (get product-id shipment) 
      "delivered" 
      tx-sender 
      "Product delivered"
    ))
    (unwrap-panic (update-participant-metrics tx-sender "delivery-completed"))
    (var-set total-deliveries-completed (+ (var-get total-deliveries-completed) u1))
    (ok true)
  )
)

(define-public (receive-shipment (shipment-id uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (product (unwrap! (get-product (get product-id shipment)) err-not-found))
    )
    (asserts! (is-eq (get to shipment) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status shipment) "delivered") err-invalid-status)
    
    (map-set products
      { product-id: (get product-id shipment) }
      (merge product { status: "received" })
    )
    
    (unwrap-panic (add-product-event 
      (get product-id shipment) 
      "received" 
      tx-sender 
      "Product received and confirmed"
    ))
    (ok true)
  )
)

(define-private (add-product-event (product-id uint) (event-type (string-ascii 30)) (actor principal) (details (string-ascii 100)))
  (let
    (
      (event-id (var-get next-event-id))
    )
    (map-set product-history
      { product-id: product-id, event-id: event-id }
      {
        event-type: event-type,
        actor: actor,
        timestamp: stacks-block-height,
        details: details
      }
    )
    (var-set next-event-id (+ event-id u1))
    (ok event-id)
  )
)

(define-public (verify-product-authenticity (product-id uint))
  (let
    (
      (product (unwrap! (get-product product-id) err-not-found))
    )
    (ok {
      product-id: product-id,
      manufacturer: (get manufacturer product),
      current-owner: (get current-owner product),
      status: (get status product),
      created-at: (get created-at product)
    })
  )
)

(define-read-only (get-product-chain (product-id uint))
  (let
    (
      (product (unwrap! (get-product product-id) err-not-found))
    )
    (ok {
      product: product,
      manufacturer-verified: (is-some (get-participant-role (get manufacturer product)))
    })
  )
)

(define-public (create-inspection (product-id uint) (inspection-type (string-ascii 30)) (notes (string-ascii 200)))
  (let
    (
      (inspection-id (var-get next-inspection-id))
      (product (unwrap! (get-product product-id) err-not-found))
      (inspector-role (get-participant-role tx-sender))
    )
    (asserts! (is-some inspector-role) err-unauthorized)
    (asserts! (is-eq (get role (unwrap-panic inspector-role)) "inspector") err-unauthorized)
    
    (map-set quality-inspections
      { inspection-id: inspection-id }
      {
        product-id: product-id,
        inspector: tx-sender,
        inspection-type: inspection-type,
        status: "pending",
        score: u0,
        notes: notes,
        timestamp: stacks-block-height
      }
    )
    
    (unwrap-panic (add-product-event product-id "inspection-created" tx-sender "Quality inspection initiated"))
    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)
  )
)

(define-public (complete-inspection (inspection-id uint) (passed bool) (score uint))
  (let
    (
      (inspection (unwrap! (get-inspection inspection-id) err-not-found))
      (inspector-role (get-participant-role tx-sender))
    )
    (asserts! (is-some inspector-role) err-unauthorized)
    (asserts! (is-eq (get role (unwrap-panic inspector-role)) "inspector") err-unauthorized)
    (asserts! (is-eq (get inspector inspection) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status inspection) "pending") err-invalid-status)
    (asserts! (<= score u100) err-invalid-status)
    
    (map-set quality-inspections
      { inspection-id: inspection-id }
      (merge inspection {
        status: (if passed "passed" "failed"),
        score: score
      })
    )
    
    (unwrap-panic (add-product-event 
      (get product-id inspection) 
      (if passed "inspection-passed" "inspection-failed")
      tx-sender 
      (if passed "Quality inspection passed" "Quality inspection failed")
    ))
    (ok true)
  )
)

(define-public (require-inspection-before-shipment (product-id uint))
  (let
    (
      (product (unwrap! (get-product product-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner product) tx-sender) err-unauthorized)
    (asserts! (has-valid-inspection product-id) err-inspection-pending)
    (ok true)
  )
)

(define-read-only (has-valid-inspection (product-id uint))
  (let
    (
      (inspection-exists (get-latest-inspection product-id))
    )
    (match inspection-exists
      inspection (is-eq (get status inspection) "passed")
      false
    )
  )
)

(define-read-only (get-latest-inspection (product-id uint))
  (let
    (
      (inspection-id (- (var-get next-inspection-id) u1))
    )
    (get-inspection-for-product product-id inspection-id)
  )
)

(define-read-only (get-inspection-for-product (product-id uint) (inspection-id uint))
  (let
    (
      (inspection (get-inspection inspection-id))
    )
    (match inspection
      insp (if (is-eq (get product-id insp) product-id) (some insp) none)
      none
    )
  )
)

(define-public (initiate-recall (product-id uint) (reason (string-ascii 100)) (severity (string-ascii 20)))
  (let
    (
      (recall-id (var-get next-recall-id))
      (product (unwrap! (get-product product-id) err-not-found))
      (initiator-role (get-participant-role tx-sender))
    )
    (asserts! (is-some initiator-role) err-unauthorized)
    (asserts! (or 
      (is-eq (get role (unwrap-panic initiator-role)) "manufacturer")
      (is-eq (get role (unwrap-panic initiator-role)) "admin")
    ) err-unauthorized)
    (asserts! (or
      (is-eq (get manufacturer product) tx-sender)
      (is-eq (get role (unwrap-panic initiator-role)) "admin")
    ) err-unauthorized)
    
    (map-set product-recalls
      { recall-id: recall-id }
      {
        product-id: product-id,
        initiator: tx-sender,
        reason: reason,
        severity: severity,
        status: "active",
        created-at: stacks-block-height,
        resolved-at: none
      }
    )
    
    (map-set products
      { product-id: product-id }
      (merge product { status: "recalled" })
    )
    
    (unwrap-panic (add-product-event product-id "recalled" tx-sender "Product recall initiated"))
    (var-set next-recall-id (+ recall-id u1))
    (ok recall-id)
  )
)

(define-public (respond-to-recall (recall-id uint) (response-type (string-ascii 20)) (notes (string-ascii 100)))
  (let
    (
      (recall (unwrap! (get-recall recall-id) err-recall-not-found))
      (participant-role (get-participant-role tx-sender))
    )
    (asserts! (is-some participant-role) err-unauthorized)
    (asserts! (is-eq (get status recall) "active") err-invalid-status)
    
    (map-set recall-responses
      { recall-id: recall-id, participant: tx-sender }
      {
        response-type: response-type,
        timestamp: stacks-block-height,
        notes: notes
      }
    )
    
    (unwrap-panic (add-product-event 
      (get product-id recall) 
      "recall-response" 
      tx-sender 
      "Recall response submitted"
    ))
    (ok true)
  )
)

(define-public (resolve-recall (recall-id uint))
  (let
    (
      (recall (unwrap! (get-recall recall-id) err-recall-not-found))
      (product (unwrap! (get-product (get product-id recall)) err-not-found))
      (initiator-role (get-participant-role tx-sender))
    )
    (asserts! (is-some initiator-role) err-unauthorized)
    (asserts! (or 
      (is-eq (get role (unwrap-panic initiator-role)) "manufacturer")
      (is-eq (get role (unwrap-panic initiator-role)) "admin")
    ) err-unauthorized)
    (asserts! (or
      (is-eq (get initiator recall) tx-sender)
      (is-eq (get role (unwrap-panic initiator-role)) "admin")
    ) err-unauthorized)
    (asserts! (is-eq (get status recall) "active") err-invalid-status)
    
    (map-set product-recalls
      { recall-id: recall-id }
      (merge recall {
        status: "resolved",
        resolved-at: (some stacks-block-height)
      })
    )
    
    (map-set products
      { product-id: (get product-id recall) }
      (merge product { status: "recall-resolved" })
    )
    
    (unwrap-panic (add-product-event 
      (get product-id recall) 
      "recall-resolved" 
      tx-sender 
      "Product recall resolved"
    ))
    (ok true)
  )
)

(define-read-only (is-product-recalled (product-id uint))
  (let
    (
      (product (unwrap! (get-product product-id) err-not-found))
    )
    (ok (is-eq (get status product) "recalled"))
  )
)

(define-read-only (get-active-recalls-for-product (product-id uint))
  (let
    (
      (recall-id (- (var-get next-recall-id) u1))
    )
    (get-recall-for-product product-id recall-id)
  )
)

(define-read-only (get-recall-for-product (product-id uint) (recall-id uint))
  (let
    (
      (recall (get-recall recall-id))
    )
    (match recall
      rec (if (and 
        (is-eq (get product-id rec) product-id)
        (is-eq (get status rec) "active")
      ) (some rec) none)
      none
    )
  )
)

(define-private (update-participant-metrics (participant principal) (action (string-ascii 20)))
  (let
    (
      (current-metrics (default-to {
        products-created: u0,
        shipments-handled: u0,
        deliveries-completed: u0,
        average-delivery-time: u0,
        quality-score: u0,
        total-inspections: u0,
        recalls-initiated: u0
      } (get-participant-metrics participant)))
    )
    (map-set participant-metrics
      { participant: participant }
      (if (is-eq action "product-created")
        (merge current-metrics { products-created: (+ (get products-created current-metrics) u1) })
        (if (is-eq action "shipment-handled")
          (merge current-metrics { shipments-handled: (+ (get shipments-handled current-metrics) u1) })
          (if (is-eq action "delivery-completed")
            (merge current-metrics { deliveries-completed: (+ (get deliveries-completed current-metrics) u1) })
            current-metrics
          )
        )
      )
    )
    (ok true)
  )
)

(define-public (calculate-period-metrics (period-start uint) (period-end uint))
  (let
    (
      (products-in-period (count-products-in-period period-start period-end))
      (shipments-in-period (count-shipments-in-period period-start period-end))
    )
    (asserts! (< period-start period-end) err-invalid-timeframe)
    
    (map-set time-period-metrics
      { period-start: period-start, period-end: period-end }
      {
        products-created: products-in-period,
        shipments-completed: shipments-in-period,
        average-transit-time: u0,
        on-time-delivery-rate: u0,
        quality-pass-rate: u0,
        total-recalls: u0
      }
    )
    (ok true)
  )
)

(define-read-only (count-products-in-period (start-time uint) (end-time uint))
  (let
    (
      (current-id (var-get next-product-id))
      (result (fold count-products-helper (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { count: u0, start: start-time, end: end-time }))
    )
    (get count result)
  )
)

(define-read-only (count-shipments-in-period (start-time uint) (end-time uint))
  (let
    (
      (current-id (var-get next-shipment-id))
      (result (fold count-shipments-helper (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { count: u0, start: start-time, end: end-time }))
    )
    (get count result)
  )
)

(define-read-only (count-products-helper (id uint) (acc { count: uint, start: uint, end: uint }))
  (let
    (
      (product (get-product id))
    )
    (match product
      prod (if (and 
        (>= (get created-at prod) (get start acc))
        (<= (get created-at prod) (get end acc))
      ) 
        (merge acc { count: (+ (get count acc) u1) })
        acc
      )
      acc
    )
  )
)

(define-read-only (count-shipments-helper (id uint) (acc { count: uint, start: uint, end: uint }))
  (let
    (
      (shipment (get-shipment id))
    )
    (match shipment
      ship (if (and 
        (>= (get created-at ship) (get start acc))
        (<= (get created-at ship) (get end acc))
      )
        (merge acc { count: (+ (get count acc) u1) })
        acc
      )
      acc
    )
  )
)

(define-read-only (calculate-delivery-performance (participant principal))
  (let
    (
      (metrics (get-participant-metrics participant))
    )
    (match metrics
      participant-data {
        efficiency: (if (> (get shipments-handled participant-data) u0)
          (/ (* (get deliveries-completed participant-data) u100) (get shipments-handled participant-data))
          u0
        ),
        total-operations: (+ (get products-created participant-data) (get shipments-handled participant-data))
      }
      { efficiency: u0, total-operations: u0 }
    )
  )
)

(define-public (set-condition-thresholds (shipment-id uint) (min-temp uint) (max-temp uint) (min-hum uint) (max-hum uint) (max-press uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (sender-role (get-participant-role tx-sender))
    )
    (asserts! (is-some sender-role) err-unauthorized)
    (asserts! (or
      (is-eq (get from shipment) tx-sender)
      (is-eq (get carrier shipment) tx-sender)
      (is-eq (get role (unwrap-panic sender-role)) "admin")
    ) err-unauthorized)
    
    (map-set condition-thresholds
      { shipment-id: shipment-id }
      {
        min-temperature: min-temp,
        max-temperature: max-temp,
        min-humidity: min-hum,
        max-humidity: max-hum,
        max-pressure: max-press,
        monitor-enabled: true
      }
    )
    
    (map-set shipment-condition-status
      { shipment-id: shipment-id }
      {
        total-readings: u0,
        violations-count: u0,
        last-reading-id: u0,
        compliance-status: "monitoring"
      }
    )
    (ok true)
  )
)

(define-public (record-condition-reading (shipment-id uint) (temperature uint) (humidity uint) (pressure uint) (location (string-ascii 50)))
  (let
    (
      (reading-id (var-get next-condition-reading-id))
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (thresholds (unwrap! (get-condition-threshold shipment-id) err-no-threshold-set))
      (carrier-role (get-participant-role tx-sender))
      (within-limits (check-thresholds temperature humidity pressure thresholds))
      (current-status (default-to {
        total-readings: u0,
        violations-count: u0,
        last-reading-id: u0,
        compliance-status: "monitoring"
      } (get-shipment-condition-status shipment-id)))
    )
    (asserts! (is-some carrier-role) err-unauthorized)
    (asserts! (is-eq (get carrier shipment) tx-sender) err-unauthorized)
    (asserts! (get monitor-enabled thresholds) err-invalid-status)
    
    (map-set condition-readings
      { reading-id: reading-id }
      {
        shipment-id: shipment-id,
        temperature: temperature,
        humidity: humidity,
        pressure: pressure,
        recorded-by: tx-sender,
        timestamp: stacks-block-height,
        location: location,
        within-threshold: within-limits
      }
    )
    
    (map-set shipment-condition-status
      { shipment-id: shipment-id }
      {
        total-readings: (+ (get total-readings current-status) u1),
        violations-count: (if within-limits 
          (get violations-count current-status)
          (+ (get violations-count current-status) u1)
        ),
        last-reading-id: reading-id,
        compliance-status: (if within-limits "compliant" "violation-detected")
      }
    )
    
    (var-set next-condition-reading-id (+ reading-id u1))
    (ok reading-id)
  )
)

(define-public (verify-shipment-conditions (shipment-id uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (status (unwrap! (get-shipment-condition-status shipment-id) err-not-found))
    )
    (ok {
      total-readings: (get total-readings status),
      violations: (get violations-count status),
      compliance-rate: (if (> (get total-readings status) u0)
        (/ (* (- (get total-readings status) (get violations-count status)) u100) (get total-readings status))
        u100
      ),
      status: (get compliance-status status)
    })
  )
)

(define-read-only (check-thresholds (temp uint) (hum uint) (press uint) (thresholds { min-temperature: uint, max-temperature: uint, min-humidity: uint, max-humidity: uint, max-pressure: uint, monitor-enabled: bool }))
  (and
    (>= temp (get min-temperature thresholds))
    (<= temp (get max-temperature thresholds))
    (>= hum (get min-humidity thresholds))
    (<= hum (get max-humidity thresholds))
    (<= press (get max-pressure thresholds))
  )
)

(define-read-only (get-shipment-condition-history (shipment-id uint))
  (let
    (
      (status (get-shipment-condition-status shipment-id))
    )
    (match status
      data {
        total-readings: (get total-readings data),
        violations: (get violations-count data),
        last-reading: (get last-reading-id data),
        compliance: (get compliance-status data)
      }
      { total-readings: u0, violations: u0, last-reading: u0, compliance: "no-data" }
    )
  )
)

(define-public (disable-condition-monitoring (shipment-id uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (thresholds (unwrap! (get-condition-threshold shipment-id) err-not-found))
      (sender-role (get-participant-role tx-sender))
    )
    (asserts! (is-some sender-role) err-unauthorized)
    (asserts! (or
      (is-eq (get from shipment) tx-sender)
      (is-eq (get role (unwrap-panic sender-role)) "admin")
    ) err-unauthorized)
    
    (map-set condition-thresholds
      { shipment-id: shipment-id }
      (merge thresholds { monitor-enabled: false })
    )
    (ok true)
  )
)

(begin
  (map-set authorized-participants
    { participant: contract-owner }
    { role: "admin" }
  )
)
