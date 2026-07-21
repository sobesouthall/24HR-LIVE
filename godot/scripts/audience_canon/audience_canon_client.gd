class_name AudienceCanonClient
extends Node

signal completed(result: Dictionary)

const MODE_BACKEND := "backend"
const MODE_MOCK := "mock"
const MODE_SCRIPTED := "scripted"
const MODES := [MODE_BACKEND, MODE_MOCK, MODE_SCRIPTED]
const DEFAULT_ENDPOINT := "http://127.0.0.1:8787/api/audience/canonize"
const MAX_REQUEST_BYTES := 65536
const MAX_RESPONSE_BYTES := 131072
const AUTH_TOKEN_ENV_NAME := "AUDIENCE_CANON_AUTH_TOKEN"

var mode := MODE_SCRIPTED
var endpoint := DEFAULT_ENDPOINT
var timeout_seconds := 10.0
var mock_response: Dictionary = {}
var _http: HTTPRequest


func _ready() -> void:
	_ensure_http()


func configure(requested_mode: String, requested_endpoint := "", supplied_mock_response: Dictionary = {}) -> void:
	mode = requested_mode if requested_mode in MODES else MODE_SCRIPTED
	if not requested_endpoint.is_empty():
		endpoint = requested_endpoint
	mock_response = supplied_mock_response.duplicate(true)


func request_canon(payload: Dictionary) -> void:
	if mode == MODE_SCRIPTED:
		call_deferred("_emit_failure", "scripted_mode")
		return
	if mode == MODE_MOCK:
		call_deferred("_emit_mock")
		return
	if not endpoint.begins_with("http://") and not endpoint.begins_with("https://"):
		call_deferred("_emit_failure", "invalid_endpoint")
		return
	var body := JSON.stringify(payload)
	if body.to_utf8_buffer().size() > MAX_REQUEST_BYTES:
		call_deferred("_emit_failure", "request_too_large")
		return
	_ensure_http()
	_http.timeout = timeout_seconds
	var headers := PackedStringArray(["Content-Type: application/json", "Accept: application/json"])
	# Optional gateway credential supplied by the launch environment. It is never
	# serialized, saved, logged, or embedded in a project/export setting.
	var gateway_token := OS.get_environment(AUTH_TOKEN_ENV_NAME)
	if not gateway_token.is_empty():
		headers.append("Authorization: Bearer " + gateway_token)
	var error := _http.request(
		endpoint,
		headers,
		HTTPClient.METHOD_POST,
		body
	)
	if error != OK:
		call_deferred("_emit_failure", "request_start_failed")


func cancel_pending() -> void:
	if _http:
		_http.cancel_request()


func _ensure_http() -> void:
	if _http:
		return
	_http = HTTPRequest.new()
	_http.name = "AudienceCanonHTTPRequest"
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)


func _emit_mock() -> void:
	if mock_response.is_empty():
		completed.emit({"ok": false, "error_code": "mock_not_configured", "source": MODE_MOCK})
	else:
		completed.emit({"ok": true, "response": mock_response.duplicate(true), "source": MODE_MOCK})


func _emit_failure(code: String) -> void:
	completed.emit({"ok": false, "error_code": code, "source": mode})


func _on_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		completed.emit({"ok": false, "error_code": "transport_failure", "source": MODE_BACKEND})
		return
	if response_code < 200 or response_code >= 300:
		completed.emit({"ok": false, "error_code": "backend_rejected", "response_code": response_code, "source": MODE_BACKEND})
		return
	if body.size() > MAX_RESPONSE_BYTES:
		completed.emit({"ok": false, "error_code": "backend_response_too_large", "source": MODE_BACKEND})
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary:
		completed.emit({"ok": false, "error_code": "malformed_backend_response", "source": MODE_BACKEND})
		return
	var response: Dictionary = parsed
	var candidate: Variant = response.get("data", response)
	if not candidate is Dictionary:
		completed.emit({"ok": false, "error_code": "malformed_backend_response", "source": MODE_BACKEND})
		return
	var source := str(response.get("source", MODE_BACKEND))
	var error_value: Variant = response.get("error_code", "")
	var error_code := str(error_value) if error_value is String else ""
	# A backend failure envelope may still contain a complete server-validated
	# scripted fallback. It remains subject to the full client validator.
	completed.emit({
		"ok": true,
		"response": (candidate as Dictionary).duplicate(true),
		"source": source,
		"fallback_used": not bool(response.get("ok", true)),
		"error_code": error_code,
	})
