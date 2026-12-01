-- ============================================================================
-- Nova Rents - DEVELOPMENT-ONLY demo complaints for the graduation presentation
--
-- Adds 7 realistic sample complaints in the normal "just submitted" state
-- (status 'open', no admin notes, no resolution, no respondedAt) plus one unread
-- in-app notification per Admin for each of them, so the Admin Complaints Dashboard
-- and the notification bell look like real, unreviewed complaints.
--
-- Do NOT run this against production / real data.
--
-- Safety:
--   * INSERT only. Existing complaints, notifications, rentals, payments, vehicles,
--     users, activity logs and system history are never read-modified or changed.
--   * Complaints reuse existing paid rentals. Each row is only created if the rental
--     belongs to the reporting user, the rental has a 'paid' payment, the reporter does
--     not own the vehicle, and the rental/type has no other open or in-review complaint
--     (the same rules the real submission flow enforces).
--     Vehicle complaints store the rental's licensePlate; owner complaints store the
--     vehicle's real ownerId (same convention as the real flow).
--   * Idempotent: a demo complaint is skipped if a complaint with the same title
--     exists; a notification is skipped if the same Admin already has one with the same
--     message (so a notification already marked read is never re-created as unread).
--   * No hard-coded user, owner or plate IDs; only the demo rentalIds are listed.
--   * No emails, SMS or push messages are sent; this is plain SQL.
--
-- Run:  mysql -u root Nova_rents < backend/database/seeds/demo_complaints.sql
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_general_ci;
START TRANSACTION;

-- 1) Demo complaints
INSERT INTO complaints
  (userId, rentalId, complaintType, vehicleLicensePlate, ownerId,
   title, description, images, status, adminNotes, resolutionMessage, respondedAt, createdAt)
SELECT
  r.renterId,
  r.rentalId,
  d.complaintType,
  IF(d.complaintType = 'vehicle', r.licensePlate, NULL),
  IF(d.complaintType = 'owner', v.ownerId, NULL),
  d.title,
  d.description,
  NULL,
  'open',
  NULL,
  NULL,
  NULL,
  NOW() - INTERVAL d.hoursAgo HOUR
FROM (
  SELECT 2 AS rentalId, 'vehicle' AS complaintType, 3 AS hoursAgo,
    'Vehicle interior was not clean' AS title,
    'When I picked up the car, the seats and floor mats had visible dirt and there was a stale smell inside. I expected the vehicle to be cleaned before pickup. The car drove fine, but I would like the owner to be reminded about cleaning standards.' AS description
  UNION ALL SELECT 5, 'vehicle', 6,
    'Vehicle condition differs from the listing',
    'The listing photos show a clean exterior, but the car had several scratches on the rear bumper and a worn driver seat. The mechanical condition was acceptable. I would like the listing photos to be reviewed so they match the real condition.'
  UNION ALL SELECT 1, 'vehicle', 9,
    'Listed equipment missing from the vehicle',
    'The listing mentions a phone holder and a child seat that could be added on request, but neither was in the car at pickup. I had planned the trip around them. Please check whether the equipment list for this vehicle is accurate.'
  UNION ALL SELECT 3, 'vehicle', 14,
    'Unexpected vehicle condition at pickup',
    'A dashboard warning light was on when I started the car, and the fuel level was lower than the level agreed in the rental. I contacted the owner, who explained it was a sensor issue, but I would like support to review the situation.'
  UNION ALL SELECT 3, 'owner', 20,
    'Owner was slow to respond to messages',
    'Before my rental I asked the owner two questions about the pickup details and did not receive an answer for almost a day. The rental went ahead, but clearer communication would have made planning easier.'
  UNION ALL SELECT 4, 'owner', 26,
    'Pickup instructions were unclear',
    'The pickup instructions did not say which entrance of the parking area to use or where the keys would be handed over. I spent about twenty minutes finding the car. Please encourage owners to give precise pickup directions.'
  UNION ALL SELECT 2, 'owner', 32,
    'Owner was late for vehicle pickup',
    'The owner arrived about 45 minutes after the agreed pickup time and did not send a message in advance. The vehicle was in good condition once handed over, but the delay affected my schedule.'
) d
JOIN rentals r ON r.rentalId = d.rentalId
JOIN vehicles v ON v.licensePlate = r.licensePlate
JOIN rental_payments p ON p.rentalId = r.rentalId AND p.status = 'paid'
WHERE v.ownerId <> r.renterId
  AND NOT EXISTS (SELECT 1 FROM complaints c WHERE c.title = d.title)
  AND NOT EXISTS (
    SELECT 1 FROM complaints c
    WHERE c.rentalId = r.rentalId
      AND c.complaintType = d.complaintType
      AND c.status IN ('open', 'in_review')
  );

-- 2) Unread Admin notifications for the demo complaints (same wording as the real flow)
INSERT INTO notifications (userId, rentalId, type, title, message, isRead)
SELECT
  a.userId,
  c.rentalId,
  'complaint_admin',
  'New Complaint Received',
  LEFT(CONCAT(
    u.firstName, ' ', u.lastName, ' (', u.email, ') filed ',
    IF(c.complaintType = 'owner', 'an', 'a'), ' ', c.complaintType, ' complaint: ', c.title
  ), 255),
  0
FROM complaints c
JOIN users u ON u.userId = c.userId
JOIN users a ON a.role = 'admin'
WHERE c.title IN (
    'Vehicle interior was not clean',
    'Vehicle condition differs from the listing',
    'Listed equipment missing from the vehicle',
    'Unexpected vehicle condition at pickup',
    'Owner was slow to respond to messages',
    'Pickup instructions were unclear',
    'Owner was late for vehicle pickup'
  )
  AND c.status = 'open'
  AND NOT EXISTS (
    SELECT 1 FROM notifications n
    WHERE n.userId = a.userId
      AND n.type = 'complaint_admin'
      AND n.message = LEFT(CONCAT(
        u.firstName, ' ', u.lastName, ' (', u.email, ') filed ',
        IF(c.complaintType = 'owner', 'an', 'a'), ' ', c.complaintType, ' complaint: ', c.title
      ), 255)
  );

COMMIT;
