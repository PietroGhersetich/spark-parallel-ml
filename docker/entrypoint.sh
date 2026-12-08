#!/bin/bash

# Start Jupyter Notebook in the mounted working directory with a fixed token
jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser --allow-root --notebook-dir=/opt/work --IdentityProvider.token=spark &
sleep 5

# Keep the container running
tail -f /dev/null
