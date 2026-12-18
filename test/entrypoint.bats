#!/usr/bin/env bats

# shellcheck source=test/server_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/server_helpers.bash"

bats_require_minimum_version 1.5.0

everything() {
  local options
  options=$(tmux show-options -g)
  grep -vE '@kube_revamped_(value|reach|nodes|pods|dangling|cluster|user)' <<<"${options}"
  tmux list-keys
}

@test "entrypoint - git tracks the entry point and the tool as executable" {
  # Arrange
  local modes

  # Act
  modes=$(git -C "${ROOT}" ls-files --stage -- kube-revamped.tmux bin/kube-revamped)

  # Assert
  run awk '$1 != "100755" { bad++ } END { print NR ":" bad + 0 }' <<<"${modes}"
  [[ "${output}" == "2:0" ]]
}

@test "entrypoint - loading binds the context menu on M-k and turns each placeholder into its job" {
  # Arrange
  local keys
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{kube} | #{kube_context} | #{kube_namespace} end'

  # Act
  load_plugin

  # Assert
  keys=$(prefix_keys)
  run grep -c -x 'M-k' <<<"${keys}"
  [[ "${output}" == "1" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${ROOT}/bin/kube-revamped' status kube) | #('${ROOT}/bin/kube-revamped' status context) | #('${ROOT}/bin/kube-revamped' status namespace) end" ]]
  wait_for host_shows "prod-east:payments | prod-east | payments end"
}

host_walk() {
  while [[ "$#" -ge 2 ]]; do
    command tmux -S "${HOST}" resize-window -t host -x "$1"
    wait_for host_shows "$2" && printf '%s|' "$1"
    shift 2
  done
}

@test "entrypoint - a client draws the full, medium and compact forms as its width crosses the breakpoints" {
  # Arrange
  tmux set-option -g @kube_revamped_medium 'kube context'
  tmux set-option -g @kube_revamped_compact 'kube'
  tmux set-option -g status-right '[#{kube}][#{kube_context}][#{kube_namespace}]'
  load_plugin

  # Act
  run host_walk 250 '[prod-east:payments][prod-east][payments]' 150 '[prod-east:payments][prod-east][]' 90 '[prod-east][][]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - a client draws the full segment, then the medium form, then the compact form" {
  # Arrange
  tmux set-option -g @kube_revamped_icon K
  tmux set-option -g @kube_revamped_show_cluster 1
  tmux set-option -g status-right '[#{kube}]'
  load_plugin

  # Act
  run host_walk 250 '[K prod-east@c1:payments]' 150 '[prod-east:payments]' 90 '[prod-east]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - loading twice changes nothing" {
  # Arrange
  local before after
  tmux set-option -g status-right '#{kube} end'
  load_plugin
  before=$(everything)

  # Act
  load_plugin

  # Assert
  after=$(everything)
  [[ "${before}" == "${after}" ]]
}

@test "entrypoint - a checkout whose path holds a space, a quote, a hash and a percent sign loads, shows the context and takes its key" {
  # Arrange
  local copy="${BATS_TEST_TMPDIR}/it's #1 50% plug in"
  mkdir -p "${copy}"
  cp -R "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/kube-revamped.tmux" "${copy}/"
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{kube} end'
  load_plugin "${copy}"
  wait_for host_shows "prod-east:payments end"
  press C-b M-k
  wait_for host_shows "Context"

  # Act
  press Down Enter

  # Assert
  wait_for holds value "staging|default"
  wait_for host_shows "staging:default end"
}

@test "entrypoint - a default key someone else holds is left alone, and one the person names is bound" {
  # Arrange
  local table
  tmux bind-key -T prefix M-k display-message taken
  tmux bind-key -T prefix x display-message taken-too
  setting popup_key x

  # Act
  load_plugin

  # Assert
  table=$(tmux list-keys -T prefix)
  run grep -c 'M-k  *display-message taken' <<<"${table}"
  [[ "${output}" == "1" ]]
  run grep -c 'kube-revamped. popup' <<<"${table}"
  [[ "${output}" == "1" ]]
}

@test "entrypoint - a key set to off binds nothing" {
  # Arrange
  local table
  setting menu_context_key off

  # Act
  load_plugin

  # Assert
  table=$(tmux list-keys -T prefix)
  run grep -c 'kube-revamped' <<<"${table}"
  [[ "${output}" == "0" ]]
}

@test "entrypoint - a value of several lines in every option the loader reads keeps apply working and replaces the placeholder" {
  # Arrange
  local loaded loaded_names several=$'/ 8%\n/System/Volumes/VM 3%\n/x 1%'
  loaded_names=$(sh -c '. "$1/lib/state.sh" && printf "%s\n" "${KUBE_REVAMPED_SETTINGS}" | cut -f 1 && printf "%s\n" ${KUBE_REVAMPED_LIVE:-}' sh "${ROOT}")
  while IFS= read -r loaded; do
    case "${loaded}" in
    '' | *key* | render) continue ;;
    *) tmux set-option -g "@kube_revamped_${loaded}" "${several}" ;;
    esac
  done <<<"${loaded_names}"
  tmux set-option -g status-right '#{kube} end'

  # Act
  tmux run-shell "'${ROOT}/kube-revamped.tmux' >'${BATS_TEST_TMPDIR:?}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" != *'#{kube}'* ]]
}

@test "entrypoint - a status line of several lines keeps them and has its placeholder replaced" {
  # Arrange
  tmux set-option -g status-right $'a\n#{kube} \\n\nb'

  # Act
  tmux run-shell "'${ROOT}/kube-revamped.tmux' >'${BATS_TEST_TMPDIR}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux -u show-option -gqv status-right
  [[ "${output}" == $'a\n'*$' \\n\nb' ]]
  [[ "${output}" != *'#{kube}'* ]]
}

@test "entrypoint - a plan argument of several lines prints on one line and reaches tmux whole" {
  # Arrange
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  local value=$'one\n"two" \\n' script="REVAMPED_LIB=\$1/lib; . \"\${REVAMPED_LIB}/kube.sh\"; KUBE_REVAMPED_PLAN=; kube_revamped_emit set-option -g @several \"\$2\"; kube_revamped_lines; kube_revamped_json; kube_revamped_send; KUBE_REVAMPED_PLAN=; kube_revamped_emit set-option -g @again \"\$2\"; kube_revamped_send_each"

  # Act
  TMUX="${TMUX_SOCKET},1,0" run "${shell[@]}" -c "${script}" sh "${ROOT}" "${value}"

  # Assert
  [[ "${lines[0]}" == 'set-option -g @several one\n"two" \\n' ]]
  [[ "${lines[1]}" == '{"bindings":[["set-option","-g","@several","one\n\"two\" \\n"]]}' ]]
  run tmux -u show-option -gqv @several
  [[ "${output}" == "${value}" ]]
  run tmux -u show-option -gqv @again
  [[ "${output}" == "${value}" ]]
}
