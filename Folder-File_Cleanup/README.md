The files in the `systemd` directory are for the purposes of automating this script.

The script is intended to truncate files after a set retention period, clearing them to preserve space.

The use-case for this script is for large folders that preserve replays on the server, specifically for SS14 servers with multiple servers pushing replays to the server directories on the replays website.

The added webhook URL and webhook message allow the machine to send a message when the service is run, finished, or both.