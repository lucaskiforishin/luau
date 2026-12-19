-- tests for nil coalescing

-- nil falls through to the right-hand side:
do
    assert((nil ? 16) == 16)
end

-- false is a valid value and does not fall through:
do
    assert((false ? 16) == false)
end

-- all values besides nil do not fall through:
do
    assert((149 ? 16) == 149)
end

-- rhs is evaluated lazily:
do
    local calls = 0
    local function fallback()
        calls += 1
        return 42
    end

    assert((false ? fallback()) == false)
    assert(calls == 0)

    assert((nil ? fallback()) == 42)
    assert(calls == 1)
end

return "OK"
