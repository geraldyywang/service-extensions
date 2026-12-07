-- handle:body() yields with FilterHeadersStatus::StopAllIterationAndWatermark,
-- which dynamic_test.cc currently rejects as a non-continue header status.
local stream_context = {
  request_headers_seen = false,
  request_completed = false,
  response_headers_seen = false,
  response_completed = false,
}

function envoy_on_request(request_handle)
  run_test("lifecycle request headers reads header and sets state", function()
    assert(request_handle:headers():get("e2e-request") == "initial")
    stream_context.request_headers_seen = true
  end)

  run_test("lifecycle request phase preserves state from request headers", function()
    assert(stream_context.request_headers_seen == true)
    stream_context.request_completed = true
  end)
end

function envoy_on_response(response_handle)
  run_test("lifecycle response headers reads header and preserves request state", function()
    assert(stream_context.request_completed == true)
    assert(response_handle:headers():get("e2e-response") == "reply")
    stream_context.response_headers_seen = true
  end)

  run_test("lifecycle response phase preserves state from response headers", function()
    assert(stream_context.response_headers_seen == true)
    stream_context.response_completed = true
  end)
end
