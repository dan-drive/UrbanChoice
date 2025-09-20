
;; title: UrbanChoice
;; version: 1.0.0
;; summary: Community planning platform for neighborhood development and infrastructure projects
;; description: A smart contract that enables community members to propose, vote on, and fund neighborhood development projects

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROJECT_NOT_FOUND (err u101))
(define-constant ERR_VOTING_CLOSED (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_INSUFFICIENT_FUNDS (err u104))
(define-constant ERR_PROJECT_NOT_APPROVED (err u105))
(define-constant ERR_INVALID_AMOUNT (err u106))

(define-constant VOTING_PERIOD u2016) ;; ~2 weeks in blocks (assuming 10 min block time)
(define-constant MIN_VOTES_REQUIRED u10)
(define-constant APPROVAL_THRESHOLD u60) ;; 60% approval required

;; data vars
(define-data-var next-project-id uint u1)
(define-data-var total-community-fund uint u0)

;; data maps
(define-map projects
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    category: (string-ascii 50),
    requested-amount: uint,
    votes-for: uint,
    votes-against: uint,
    total-voters: uint,
    proposal-block: uint,
    status: (string-ascii 20), ;; "active", "approved", "rejected", "funded", "completed"
    funded-amount: uint
  }
)

(define-map project-votes
  {project-id: uint, voter: principal}
  {vote: bool, block-height: uint}
)

(define-map community-members
  principal
  {
    reputation: uint,
    projects-proposed: uint,
    votes-cast: uint,
    is-verified: bool
  }
)

(define-map project-funders
  {project-id: uint, funder: principal}
  uint ;; amount funded
)

;; public functions

;; Initialize community member
(define-public (join-community)
  (let ((member (default-to {reputation: u0, projects-proposed: u0, votes-cast: u0, is-verified: false}
                           (map-get? community-members tx-sender))))
    (map-set community-members tx-sender member)
    (ok true)
  )
)

;; Propose a new project
(define-public (propose-project (title (string-ascii 100))
                               (description (string-utf8 500))
                               (category (string-ascii 50))
                               (requested-amount uint))
  (let ((project-id (var-get next-project-id))
        (member (default-to {reputation: u0, projects-proposed: u0, votes-cast: u0, is-verified: false}
                           (map-get? community-members tx-sender))))
    (asserts! (> requested-amount u0) ERR_INVALID_AMOUNT)

    ;; Create the project
    (map-set projects project-id {
      proposer: tx-sender,
      title: title,
      description: description,
      category: category,
      requested-amount: requested-amount,
      votes-for: u0,
      votes-against: u0,
      total-voters: u0,
      proposal-block: block-height,
      status: "active",
      funded-amount: u0
    })

    ;; Update member stats
    (map-set community-members tx-sender
      (merge member {projects-proposed: (+ (get projects-proposed member) u1)}))

    ;; Increment project ID
    (var-set next-project-id (+ project-id u1))

    (ok project-id)
  )
)

;; Vote on a project
(define-public (vote-on-project (project-id uint) (vote bool))
  (let ((project (unwrap! (map-get? projects project-id) ERR_PROJECT_NOT_FOUND))
        (member (default-to {reputation: u0, projects-proposed: u0, votes-cast: u0, is-verified: false}
                           (map-get? community-members tx-sender)))
        (voting-key {project-id: project-id, voter: tx-sender}))

    ;; Check if voting is still open
    (asserts! (is-eq (get status project) "active") ERR_VOTING_CLOSED)
    (asserts! (< block-height (+ (get proposal-block project) VOTING_PERIOD)) ERR_VOTING_CLOSED)

    ;; Check if user hasn't voted yet
    (asserts! (is-none (map-get? project-votes voting-key)) ERR_ALREADY_VOTED)

    ;; Record the vote
    (map-set project-votes voting-key {vote: vote, block-height: block-height})

    ;; Update project vote counts
    (map-set projects project-id
      (merge project {
        votes-for: (if vote (+ (get votes-for project) u1) (get votes-for project)),
        votes-against: (if vote (get votes-against project) (+ (get votes-against project) u1)),
        total-voters: (+ (get total-voters project) u1)
      }))

    ;; Update member stats
    (map-set community-members tx-sender
      (merge member {
        votes-cast: (+ (get votes-cast member) u1),
        reputation: (+ (get reputation member) u1)
      }))

    (ok true)
  )
)

;; Finalize voting and determine project approval
(define-public (finalize-voting (project-id uint))
  (let ((project (unwrap! (map-get? projects project-id) ERR_PROJECT_NOT_FOUND)))
    ;; Check if voting period has ended
    (asserts! (>= block-height (+ (get proposal-block project) VOTING_PERIOD)) ERR_VOTING_CLOSED)
    (asserts! (is-eq (get status project) "active") ERR_VOTING_CLOSED)

    ;; Check if minimum votes requirement is met
    (let ((total-votes (get total-voters project))
          (votes-for (get votes-for project))
          (approval-rate (if (> total-votes u0)
                           (/ (* votes-for u100) total-votes)
                           u0)))

      (if (and (>= total-votes MIN_VOTES_REQUIRED)
               (>= approval-rate APPROVAL_THRESHOLD))
        ;; Project approved
        (begin
          (map-set projects project-id (merge project {status: "approved"}))
          (ok "approved"))
        ;; Project rejected
        (begin
          (map-set projects project-id (merge project {status: "rejected"}))
          (ok "rejected"))))
  )
)

;; Fund an approved project
(define-public (fund-project (project-id uint) (amount uint))
  (let ((project (unwrap! (map-get? projects project-id) ERR_PROJECT_NOT_FOUND))
        (funder-key {project-id: project-id, funder: tx-sender})
        (current-funding (default-to u0 (map-get? project-funders funder-key))))

    (asserts! (is-eq (get status project) "approved") ERR_PROJECT_NOT_APPROVED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)

    ;; Transfer STX to contract (in real implementation, you'd handle STX transfers)
    ;; For now, we'll just track the funding commitment

    ;; Update funder record
    (map-set project-funders funder-key (+ current-funding amount))

    ;; Update project funding
    (let ((new-funded-amount (+ (get funded-amount project) amount)))
      (map-set projects project-id (merge project {funded-amount: new-funded-amount}))

      ;; Check if fully funded
      (if (>= new-funded-amount (get requested-amount project))
        (begin
          (map-set projects project-id (merge project {status: "funded"}))
          (ok "fully-funded"))
        (ok "partially-funded")))
  )
)

;; Mark project as completed (only proposer can do this)
(define-public (complete-project (project-id uint))
  (let ((project (unwrap! (map-get? projects project-id) ERR_PROJECT_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get proposer project)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project) "funded") ERR_PROJECT_NOT_APPROVED)

    (map-set projects project-id (merge project {status: "completed"}))

    ;; Increase proposer's reputation
    (let ((member (default-to {reputation: u0, projects-proposed: u0, votes-cast: u0, is-verified: false}
                             (map-get? community-members tx-sender))))
      (map-set community-members tx-sender
        (merge member {reputation: (+ (get reputation member) u10)})))

    (ok true)
  )
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

;; Get community member info
(define-read-only (get-member-info (member principal))
  (map-get? community-members member)
)

;; Get user's vote on a project
(define-read-only (get-user-vote (project-id uint) (voter principal))
  (map-get? project-votes {project-id: project-id, voter: voter})
)

;; Get funding info for a project and funder
(define-read-only (get-funding-info (project-id uint) (funder principal))
  (map-get? project-funders {project-id: project-id, funder: funder})
)

;; Get next project ID
(define-read-only (get-next-project-id)
  (var-get next-project-id)
)

;; Check if voting is still open for a project
(define-read-only (is-voting-open (project-id uint))
  (match (map-get? projects project-id)
    project (and (is-eq (get status project) "active")
                 (< block-height (+ (get proposal-block project) VOTING_PERIOD)))
    false
  )
)

;; Get project statistics
(define-read-only (get-project-stats (project-id uint))
  (match (map-get? projects project-id)
    project (some {
      total-votes: (get total-voters project),
      approval-rate: (if (> (get total-voters project) u0)
                       (/ (* (get votes-for project) u100) (get total-voters project))
                       u0),
      funding-progress: (if (> (get requested-amount project) u0)
                          (/ (* (get funded-amount project) u100) (get requested-amount project))
                          u0)
    })
    none
  )
)

;; private functions

;; Helper function to calculate voting deadline
(define-private (get-voting-deadline (project-id uint))
  (match (map-get? projects project-id)
    project (+ (get proposal-block project) VOTING_PERIOD)
    u0
  )
)

