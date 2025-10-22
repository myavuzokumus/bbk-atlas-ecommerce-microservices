#!/bin/bash
set -e

echo "Starting Couchbase Server..."

# Start Couchbase in the background
/entrypoint.sh couchbase-server &
COUCHBASE_PID=$!

echo "Couchbase PID: $COUCHBASE_PID"

# Initialize in background
(
    echo "Waiting for Couchbase to be ready..."
    
    # Wait for Couchbase to start
    for i in {1..60}; do
        if curl -s http://localhost:8091/pools > /dev/null 2>&1; then
            echo "Couchbase is ready!"
            sleep 5
            
            # Initialize cluster
            echo "Initializing Couchbase cluster..."
            /opt/couchbase/bin/couchbase-cli cluster-init \
                --cluster localhost:8091 \
                --cluster-username admin \
                --cluster-password admin123 \
                --cluster-name atlas-cluster \
                --cluster-ramsize 512 \
                --cluster-index-ramsize 256 \
                --services data,index,query \
                --index-storage-setting default || echo "Cluster already initialized"
            
            sleep 3
            
            # Create buckets for each microservice
            echo "Creating buckets for microservices..."
            
            # User Service Bucket
            /opt/couchbase/bin/couchbase-cli bucket-create \
                --cluster localhost:8091 \
                --username admin \
                --password admin123 \
                --bucket atlas_users \
                --bucket-type couchbase \
                --bucket-ramsize 256 \
                --bucket-replica 0 \
                --enable-flush 1 || echo "Bucket atlas_users already exists"
            
            # Catalog Service Bucket
            /opt/couchbase/bin/couchbase-cli bucket-create \
                --cluster localhost:8091 \
                --username admin \
                --password admin123 \
                --bucket atlas_catalog \
                --bucket-type couchbase \
                --bucket-ramsize 256 \
                --bucket-replica 0 \
                --enable-flush 1 || echo "Bucket atlas_catalog already exists"
            
            # Payment Service Bucket
            /opt/couchbase/bin/couchbase-cli bucket-create \
                --cluster localhost:8091 \
                --username admin \
                --password admin123 \
                --bucket atlas_payments \
                --bucket-type couchbase \
                --bucket-ramsize 256 \
                --bucket-replica 0 \
                --enable-flush 1 || echo "Bucket atlas_payments already exists"
            
            echo "Couchbase initialization complete! Created 3 buckets for microservices."
            exit 0
        fi
        echo "Waiting... ($i/60)"
        sleep 2
    done
    
    echo "WARNING: Couchbase initialization timeout"
) &

# Wait for main process
wait $COUCHBASE_PID
