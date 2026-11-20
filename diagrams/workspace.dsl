workspace "Multicloud Landing Zone Parity" "C4 model for project 1" {
  model {
    ccoe = person "Cloud Center of Excellence" "Owns standards and guardrails"
    wl = person "Workload team" "Requests containers"
    idp = softwareSystem "Entra ID" "Enterprise identity provider" "External"
    siem = softwareSystem "SIEM and log lake" "Central detections and evidence" "External"
    aws = softwareSystem "AWS Organizations" "Control Tower and SCPs" "External"
    azure = softwareSystem "Azure management groups" "Policy and RBAC" "External"
    gcp = softwareSystem "GCP organization" "Org Policy and folders" "External"
    lz = softwareSystem "Landing Zone Platform" "Parity model, baselines, vending" {
      cat = container "Guardrail catalogue" "YAML plus JSON Schema" "YAML"
      mods = container "Baseline modules" "Per cloud IaC" "OpenTofu"
      pol = container "Policy checks" "Plan JSON validation" "Rego"
      vend = container "Vending contract" "Request validation and placement" "Python"
    }
    ccoe -> cat "Maintains"
    wl -> vend "Submits requests"
    cat -> mods "Defines intent for"
    cat -> pol "Defines standards for"
    mods -> aws "Applies guardrails"
    mods -> azure "Applies guardrails"
    mods -> gcp "Applies guardrails"
    vend -> aws "Creates accounts"
    vend -> azure "Creates subscriptions"
    vend -> gcp "Creates projects"
    idp -> aws "Federates"
    idp -> azure "Authenticates"
    idp -> gcp "Federates"
    aws -> siem "Audit logs"
    azure -> siem "Audit logs"
    gcp -> siem "Audit logs"
  }
  views {
    systemContext lz "Context" { include * autolayout lr }
    container lz "Containers" { include * autolayout lr }
    theme default
  }
}
