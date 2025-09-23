{
  "app_name": "${app_name}",
  "environment": "${environment}",
  "version": "${app_version}",
  "config": {
    "database": {
      "host": "${db_host}",
      "port": ${db_port},
      "name": "${db_name}",
      "ssl_mode": "${db_ssl_mode}"
    },
    "cache": {
      "enabled": ${cache_enabled},
      "type": "${cache_type}",
      "host": "${cache_host}",
      "port": ${cache_port},
      "ttl": ${cache_ttl}
    },
    "logging": {
      "level": "${log_level}",
      "format": "${log_format}",
      "outputs": [
        %{ for output in log_outputs ~}
        "${output}"${output != log_outputs[length(log_outputs)-1] ? "," : ""}
        %{ endfor ~}
      ]
    },
    "features": {
      %{ for feature, enabled in features ~}
      "${feature}": ${enabled}${feature != keys(features)[length(keys(features))-1] ? "," : ""}
      %{ endfor ~}
    },
    "security": {
      "cors_enabled": ${cors_enabled},
      "allowed_origins": [
        %{ for origin in allowed_origins ~}
        "${origin}"${origin != allowed_origins[length(allowed_origins)-1] ? "," : ""}
        %{ endfor ~}
      ],
      "rate_limiting": {
        "enabled": ${rate_limiting_enabled},
        "requests_per_minute": ${rate_limit_rpm}
      }
    },
    "monitoring": {
      "metrics_enabled": ${metrics_enabled},
      "health_check_path": "${health_check_path}",
      "readiness_check_path": "${readiness_check_path}"
    }
  }
}