(define-map departments
  { department-id: uint }
  {
    department-name: (string-ascii 50),
    manager-principal: principal,
    essential-staff: uint,
    mission-critical: bool,
    coop-status: (string-ascii 15)
  }
)

(define-map essential-functions
  { function-id: uint }
  {
    department-id: uint,
    function-name: (string-ascii 50),
    rto-hours: uint,
    rpo-hours: uint,
    dependencies: uint,
    criticality: (string-ascii 15)
  }
)

(define-map succession-plans
  { succession-id: uint }
  {
    department-id: uint,
    position-name: (string-ascii 50),
    primary-successor: principal,
    backup-successor: principal,
    training-date: uint,
    status: (string-ascii 15)
  }
)

(define-map alternate-facilities
  { facility-id: uint }
  {
    department-id: uint,
    facility-name: (string-ascii 50),
    capacity: uint,
    location: (string-ascii 50),
    equipment-available: bool,
    operational-status: (string-ascii 15)
  }
)

(define-map exercises
  { exercise-id: uint }
  {
    department-id: uint,
    exercise-type: (string-ascii 30),
    scheduled-date: uint,
    participants: uint,
    results: (string-ascii 100),
    status: (string-ascii 15)
  }
)

(define-data-var total-departments uint u0)
(define-data-var total-functions uint u0)
(define-data-var total-successions uint u0)
(define-data-var total-facilities uint u0)
(define-data-var total-exercises uint u0)

(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_DEPARTMENT_NOT_FOUND (err u101))
(define-constant ERR_INVALID_RTO (err u102))
(define-constant ERR_FUNCTION_NOT_FOUND (err u103))
(define-constant ERR_INVALID_CAPACITY (err u104))

(define-public (register-department
  (department-id uint)
  (name (string-ascii 50))
  (essential-staff-count uint)
  (mission-critical bool)
)
  (begin
    (map-set departments
      { department-id: department-id }
      {
        department-name: name,
        manager-principal: tx-sender,
        essential-staff: essential-staff-count,
        mission-critical: mission-critical,
        coop-status: "registered"
      }
    )
    (var-set total-departments (+ (var-get total-departments) u1))
    (ok department-id)
  )
)

(define-public (identify-essential-function
  (function-id uint)
  (department-id uint)
  (name (string-ascii 50))
  (rto-hours uint)
  (rpo-hours uint)
)
  (if (is-some (map-get? departments { department-id: department-id }))
    (begin
      (map-set essential-functions
        { function-id: function-id }
        {
          department-id: department-id,
          function-name: name,
          rto-hours: rto-hours,
          rpo-hours: rpo-hours,
          dependencies: u0,
          criticality: "essential"
        }
      )
      (var-set total-functions (+ (var-get total-functions) u1))
      (ok function-id)
    )
    ERR_DEPARTMENT_NOT_FOUND
  )
)

(define-public (establish-succession-plan
  (succession-id uint)
  (department-id uint)
  (position (string-ascii 50))
  (primary principal)
  (backup principal)
)
  (if (is-some (map-get? departments { department-id: department-id }))
    (begin
      (map-set succession-plans
        { succession-id: succession-id }
        {
          department-id: department-id,
          position-name: position,
          primary-successor: primary,
          backup-successor: backup,
          training-date: u0,
          status: "active"
        }
      )
      (var-set total-successions (+ (var-get total-successions) u1))
      (ok succession-id)
    )
    ERR_DEPARTMENT_NOT_FOUND
  )
)

(define-public (designate-alternate-facility
  (facility-id uint)
  (department-id uint)
  (name (string-ascii 50))
  (capacity uint)
  (location (string-ascii 50))
  (equipment-available bool)
)
  (if (and (is-some (map-get? departments { department-id: department-id })) (> capacity u0))
    (begin
      (map-set alternate-facilities
        { facility-id: facility-id }
        {
          department-id: department-id,
          facility-name: name,
          capacity: capacity,
          location: location,
          equipment-available: equipment-available,
          operational-status: "standby"
        }
      )
      (var-set total-facilities (+ (var-get total-facilities) u1))
      (ok facility-id)
    )
    (if (is-none (map-get? departments { department-id: department-id }))
      ERR_DEPARTMENT_NOT_FOUND
      ERR_INVALID_CAPACITY
    )
  )
)

(define-public (schedule-exercise
  (exercise-id uint)
  (department-id uint)
  (exercise-type (string-ascii 30))
  (scheduled-date uint)
  (participants-count uint)
)
  (if (is-some (map-get? departments { department-id: department-id }))
    (begin
      (map-set exercises
        { exercise-id: exercise-id }
        {
          department-id: department-id,
          exercise-type: exercise-type,
          scheduled-date: scheduled-date,
          participants: participants-count,
          results: "",
          status: "scheduled"
        }
      )
      (var-set total-exercises (+ (var-get total-exercises) u1))
      (ok exercise-id)
    )
    ERR_DEPARTMENT_NOT_FOUND
  )
)

(define-read-only (get-department (department-id uint))
  (map-get? departments { department-id: department-id })
)

(define-read-only (get-essential-function (function-id uint))
  (map-get? essential-functions { function-id: function-id })
)

(define-read-only (get-succession-plan (succession-id uint))
  (map-get? succession-plans { succession-id: succession-id })
)

(define-read-only (get-alternate-facility (facility-id uint))
  (map-get? alternate-facilities { facility-id: facility-id })
)

(define-read-only (get-exercise (exercise-id uint))
  (map-get? exercises { exercise-id: exercise-id })
)

(define-read-only (get-total-departments)
  (var-get total-departments)
)

(define-read-only (get-total-functions)
  (var-get total-functions)
)

(define-read-only (get-total-successions)
  (var-get total-successions)
)

(define-read-only (get-total-facilities)
  (var-get total-facilities)
)

(define-read-only (get-total-exercises)
  (var-get total-exercises)
)

