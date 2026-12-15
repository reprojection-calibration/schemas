UPDATE camera_info
SET camera_model = ?
WHERE step_id = ?
  AND asset_id = ?;