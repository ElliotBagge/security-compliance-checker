#!/bin/bash

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
temp_dir=$(mktemp -d)
stub_dir="$temp_dir/bin"
call_log="$temp_dir/check-calls.log"
mkdir "$stub_dir"

cleanup() {
    rm -rf "$temp_dir"
}
trap cleanup EXIT

for command_name in hostname sudo apt stat; do
    cat > "$stub_dir/$command_name" <<'STUB'
#!/bin/bash
printf '%s\n' "${0##*/}" >> "$CHECK_CALL_LOG"
exit 99
STUB
    chmod +x "$stub_dir/$command_name"
done

failures=0

run_checker() {
    local output_file="$temp_dir/output.log"

    if PATH="$stub_dir:$PATH" CHECK_CALL_LOG="$call_log" \
        bash "$script_dir/security_checker.sh" "$@" >"$output_file" 2>&1; then
        actual_status=0
    else
        actual_status=$?
    fi
    actual_output=$(<"$output_file")
}

assert_status() {
    local expected_status=$1
    local description=$2

    if [ "$actual_status" -eq "$expected_status" ]; then
        printf 'PASS: %s exits with %s\n' "$description" "$expected_status"
    else
        printf 'FAIL: %s exited with %s, expected %s\n' \
            "$description" "$actual_status" "$expected_status" >&2
        failures=$((failures + 1))
    fi
}

assert_output_contains() {
    local expected_text=$1
    local description=$2

    if [[ "$actual_output" == *"$expected_text"* ]]; then
        printf 'PASS: %s\n' "$description"
    else
        printf 'FAIL: %s\nOutput was:\n%s\n' "$description" "$actual_output" >&2
        failures=$((failures + 1))
    fi
}

assert_checks_not_run() {
    local description=$1

    if [ ! -s "$call_log" ] &&
        [[ "$actual_output" != *"SECURITY COMPLIANCE CHECKER"* ]] &&
        [[ "$actual_output" != *"Datorns namn är:"* ]]; then
        printf 'PASS: %s\n' "$description"
    else
        printf 'FAIL: %s\n' "$description" >&2
        if [ -s "$call_log" ]; then
            printf 'Check commands called: %s\n' "$(<"$call_log")" >&2
        fi
        failures=$((failures + 1))
    fi
}

: > "$call_log"
run_checker --help
assert_status 0 "--help"
assert_output_contains "Security Compliance Checker" "--help displays the program name"
assert_output_contains "Användning:" "--help displays usage"
assert_output_contains "--help" "--help lists the help option"
assert_output_contains "--version" "--help lists the version option"
assert_checks_not_run "--help does not execute security checks"

: > "$call_log"
run_checker --version
assert_status 0 "--version"
assert_output_contains "Security Compliance Checker version 1.0" \
    "--version displays version 1.0"
assert_checks_not_run "--version does not execute security checks"

run_checker --unknown-option
assert_status 1 "an invalid argument"
assert_output_contains "FEL: Okänt argument: --unknown-option" \
    "an invalid argument displays an error"

run_checker --help --version
assert_status 2 "too many arguments"
assert_output_contains "FEL: Ange högst ett argument åt gången." \
    "too many arguments display an error"

if [ "$failures" -ne 0 ]; then
    printf 'FAILED: %s argument test(s)\n' "$failures" >&2
    exit 1
fi

printf 'All argument tests passed.\n'
