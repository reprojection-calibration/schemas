CREATE TABLE IF NOT EXISTS assets
(
    id      INTEGER PRIMARY KEY,
    type    TEXT    NOT NULL CHECK (
        type IN ('camera', 'imu', 'target')
        ),
    name    TEXT    NOT NULL,

    UNIQUE (type, name)
);