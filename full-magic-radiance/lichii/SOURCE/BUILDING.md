# Build Full Magic Radiance's Lichii patch
Python 3 and keystone-engine 0.9.2 are required. The assembler is an external
build tool under its own license and is not bundled. Install its requirements:
    python -m pip install -r requirements-build.txt
Then, from this SOURCE directory:
    python build_radiance_lichii.py --main-text "PATH/TO/YOUR/DECODED/text.bin" --output "../exefs/E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348.ips"
Use only the matching locally decoded main .text from your owned game. The
script verifies its SHA-256 and original hook signature before assembling the
actual accepted candidate-02 condition. It uses the same assembly as the
historical generator but removes unrelated tunic/resource build dependencies.
No game text or extracted resources are included. Do not redistribute them.
The shipped IPS SHA-256 is:
88a8c4b5a30b39b5a4b9613ab5f5e7aa7b443728bc1ca4c4831a6a1e983ffe73
