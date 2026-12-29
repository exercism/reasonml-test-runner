#!/usr/bin/env bash

# Synopsis:
# Run the test runner on a solution.

# Arguments:
# $1: exercise slug
# $2: absolute path to solution folder
# $3: absolute path to output directory

# Output:
# Writes the test results to a results.json file in the passed-in output directory.
# The test results are formatted according to the specifications at https://github.com/exercism/docs/blob/main/building/tooling/test-runners/interface.md

# Example:
# ./bin/run.sh two-fer /absolute/path/to/two-fer/solution/folder/ /absolute/path/to/output/directory/

# If any required arguments is missing, print the usage and exit
if [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]; then
    echo "usage: ./bin/run.sh exercise-slug /absolute/path/to/two-fer/solution/folder/ /absolute/path/to/output/directory/"
    exit 1
fi

slug="$1"
input_dir="${2%/}"
output_dir="${3%/}"
root_dir=$(realpath "$(dirname "$0")/..")
results_file="${output_dir}/results.json"

# Create the output directory if it doesn't exist
mkdir -p "${output_dir}" || exit 1

echo "${slug}: testing..."

work_dir=$(mktemp -d) || exit 1
trap 'rm -rf "${work_dir}"' EXIT

# Build and test a copy of the submission.
if test_output=$(
    exec 2>&1
    cp -R "${input_dir}/src" "${input_dir}/__tests__" "${work_dir}/" || exit 1
    if [[ -f "${input_dir}/bsconfig.json" && ! -f "${input_dir}/dune-project" ]]; then
        cp "${input_dir}/bsconfig.json" "${work_dir}/" &&
        cd "${work_dir}" &&
        mkdir -p node_modules/@glennsl &&
        ln -s "${root_dir}/node_modules/bs-platform" node_modules/bs-platform &&
        cp -R "${root_dir}/node_modules/@glennsl/bs-jest" node_modules/@glennsl/ &&
        "${root_dir}/node_modules/.bin/bsb" -make-world || exit 1
    else
        cp "${root_dir}/dune" "${root_dir}/dune-project" "${work_dir}/" &&
        cd "${work_dir}" &&
        DUNE_CACHE=disabled dune build --profile release --display quiet @melange &&
        cd _build/default/output || exit 1
    fi
    COLUMNS=1000 "${root_dir}/node_modules/.bin/jest" \
        --config '{}' --ci --bail --no-cache --runInBand --env=node --color
); then
    jq -n '{version: 1, status: "pass"}' > "${results_file}"
else
    jq -n --arg output "${test_output//"$work_dir"/"$input_dir"}" '{version: 1, status: "fail", message: $output}' > "${results_file}"
fi || exit 1

echo "${slug}: done"
