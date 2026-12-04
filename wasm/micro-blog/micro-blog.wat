(memory (export "mem") 1)

;;
;; Truncate UTF-8 input string to 5 characters
;;
;; @param {i32} offset - The offset of the input string in linear memory
;; @param {i32} length - The length of the input string in linear memory
;;
;; @returns {(i32,i32)} - The offset and length of the truncated string in linear memory
;;
(func (export "truncate")
  (param $offset i32) (param $length i32) (result i32 i32)

  (local $count i32) (local $acc i32)

  (local.set $count (i32.const 0))
  (local.set $acc (i32.const 0))

  (loop $loop
    (i32.ge_u (local.get $acc) (local.get $length))
    (i32.ge_u (local.get $count) (i32.const 5))
    i32.or
    if
      (return (local.get $offset) (local.get $acc))
    end
    (local.set $count (i32.add (local.get $count) (i32.const 1)))
    (call $bytes (i32.add (local.get $offset) (local.get $acc)))
    (i32.add (local.get $acc))
    (local.set $acc)
    br $loop

  )

  unreachable
)
(func $bytes (param $offset i32) (result i32)
  (local $lead_byte i32)
  (local.set $lead_byte (i32.load8_u (local.get $offset)))

  (i32.and (local.get $lead_byte) (i32.const 0x80))
  (i32.eq (i32.const 0))
  if
    (return (i32.const 1))
  end

  (i32.and (local.get $lead_byte) (i32.const 0xE0))
  (i32.eq (i32.const 0xC0))
  if
    (return (i32.const 2))
  end

  (i32.and (local.get $lead_byte) (i32.const 0xF0))
  (i32.eq (i32.const 0xE0))
  if
    (return (i32.const 3))
  end

  i32.const 4
  return
)
