ui = true
disable_mlock = "true"

storage "raft" {
  path    = "/vault/data"
  node_id = "node1"
}

api_addr = "https://localhost:8200"
cluster_addr = "https://localhost:8201"