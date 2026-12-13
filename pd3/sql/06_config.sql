-- Mezglu faktiskās konfigurācijas parametri; root, katra mezgla lokālā sesija.
show global variables where variable_name in (
    'version', 'version_comment', 'hostname',
    'server_id', 'server_uuid', 'port',
    'report_host', 'report_port', 'read_only',
    'super_read_only', 'gtid_mode', 'enforce_gtid_consistency',
    'log_bin', 'binlog_format', 'log_replica_updates',
    'replica_parallel_workers', 'replica_preserve_commit_order', 'group_replication_group_name',
    'group_replication_start_on_boot', 'group_replication_bootstrap_group', 'group_replication_single_primary_mode',
    'group_replication_enforce_update_everywhere_checks', 'group_replication_communication_stack', 'group_replication_local_address',
    'group_replication_group_seeds', 'group_replication_ip_allowlist', 'group_replication_ssl_mode',
    'group_replication_recovery_use_ssl', 'group_replication_consistency'
);
