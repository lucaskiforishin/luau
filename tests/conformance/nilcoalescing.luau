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

-- rhs is evaluated lazily (compound assignment):
do
    local value = false
    local calls = 0

    local function fallback()
        calls += 1
        return true
    end

    value ?= fallback()

    assert(value == false)
    assert(calls == 0)
end

-- indexed assignment evaluates everything exactly once:
do
    local t = {}

    local tableCalls = 0
    local keyCalls = 0
    local valueCalls = 0

    local function getTable()
        tableCalls += 1
        return t
    end

    local function getKey()
        keyCalls += 1
        return "value"
    end

    local function getValue()
        valueCalls += 1
        return 42
    end

    -- Initially nil, rhs is evaluated and the value is assigned
    getTable()[getKey()] ?= getValue()

    assert(t.value == 42)
    assert(tableCalls == 1)
    assert(keyCalls == 1)
    assert(valueCalls == 1)

    -- Already non-nil, rhs is skipped, but the lvalue is evaluated once
    getTable()[getKey()] ?= getValue()

    assert(t.value == 42)
    assert(tableCalls == 2)
    assert(keyCalls == 2)
    assert(valueCalls == 1)
end

return "OK"
