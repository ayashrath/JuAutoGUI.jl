#=
Creates bindings to the libevdev C package, allowing Julia programs to use them. It abstracts out the interactions 
with C (C-interop) to make the logic in the main file more readable

The variable names used, usually are same as shown in example code in libevdev library docs

The constant values (like EV_REL) are defined directly instead of using something like libevdev_event_type_from_name
as it would not only be faster, but should be stable values - so should be fine for the long run. Though still 
defined as might be useful for later work.

There is a variance in usage of Cint and Cuints (signed and unsigned) - the reason is how they are done in the C
library. I used Gemini to check stuff for me, thus needs to be tested or verified in the library itself to 
ensure they are correct.
=#

module Libevdev

using Libc # for strerror from C stuff

export LibEvdevPtr, LibUinputPtr  # types

# main functions
export libevdev_new, libev_set_name, libevdev_enable_event_type,
       libevdev_enable_event_code, libevdev_uinput_create_from_device,
       libevdev_uinput_write_event, libevdev_free, libevdev_uinput_destroy

# constants
export EV_SYN, EV_KEY, EV_REL, EV_ABS,
       SYN_REPORT, REL_X, REL_Y, REL_WHEEL,
       BTN_LEFT, BTN_RIGHT, BTN_MIDDLE

# lookup functions
export libevdev_event_type_from_name, libevdev_event_code_from_name


# Ptr{Cvoid} handles the C-side pointers.
# Just think of these as "handles" to the C objects.

"""
opaque pointer to the C `libevdev` struct. (we don't really care whats going on inside)
Think of this as a handle for an input device.
"""
const LibEvdevPtr = Ptr{Cvoid}
"""
Opaque pointer to the C `libevdev_uinput` struct. (we don't really care whats going on inside)
Think of this as a handle for a virtual uinput device.
"""
const LibUinputPtr = Ptr{Cvoid}


# 1. constants
# defined at linux/input-event-codes.h

# defined at libevdev.h
const LIBEVDEV_UINPUT_OPEN_MANAGED = Cint(-2)

# event types (kind of stuff that libevdev manages)
const EV_SYN = Cuint(0x00)
const EV_KEY = Cuint(0x01)
const EV_REL = Cuint(0x02)
const EV_ABS = Cuint(0x03)

# sync report
const SYN_REPORT = Cuint(0)

# relative axes
const REL_X = Cuint(0x00)
const REL_Y = Cuint(0x01)
const REL_WHEEL = Cuint(0x08)

# mouse buttons
const BTN_LEFT = Cuint(0x110)
const BTN_RIGHT = Cuint(0x111)
const BTN_MIDDLE = Cuint(0x112)


# 2. Helper Functions

# checks return values from C calls, and if less than 0 (if success, usually a 0) - throws a Julia error
function _check_ret(ret_val::Cint, func_name::String)
	if ret_val < 0
		# libevdev returns negative errno, so we make it positive
		err_msg = Libc.strerror(-ret_val)
		error("Error in $func_name: $err_msg (code $ret_val)")
	end
	return nothing
end


# not using _check_ret here as here we don't really need to translate the error code
"""
libevdev_event_type_from_name(name::String)::Cuint

wraps `libevdev_event_type_from_name()`.
looks up an event type (like "EV_REL") by its name.
"""
function libevdev_event_type_from_name(name::String)
	value = @ccall "libevdev".libevdev_event_type_from_name(name::Cstring)::Cint
	if value < 0
		error("Unknown event type: $name")
	end
	return Cuint(value)
end

"""
libevdev_event_code_from_name(type::Integer, name::String)::Cuint

wraps `libevdev_event_code_from_name()`.
looks up an event code (like "REL_X") by its name, given its type (for this example - `EV_REL`).
"""
function libevdev_event_code_from_name(type::Integer, name::String)
	value = @ccall "libevdev".libevdev_event_code_from_name(Cuint(type), name::Cstring)::Cint
	if value < 0
		error("Unknown event code: $name for type $type")
	end
	return Cuint(value)
end


# 3. Bindings

"""
libevdev_new()::LibEvdevPtr

wraps `libevdev_new()`.
creates a new libevdev object - a new and empty input device.
"""
function libevdev_new()
	# creates a new libevdev object
	# so just think of it as creating a new, empty input device
	dev = @ccall "libevdev".libevdev_new()::LibEvdevPtr

	if dev == C_NULL
		error("Error: Failed to create device (returned NULL)")
	end

	return dev
end

"""
libev_set_name(dev::LibEvdevPtr, name::String)

wraps `libevdev_set_name()`.
sets the name for an input device.
"""
function libev_set_name(dev::LibEvdevPtr, name::String)
	# sets a name for a input device
	@ccall "libevdev".libevdev_set_name(dev::LibEvdevPtr, name::Cstring)::Cvoid
end

"""
libevdev_enable_event_type(dev::LibEvdevPtr, type::Integer)

wraps `libevdev_enable_event_type()`.
enables an event type for an input (for example`EV_REL` for relative motion).
"""
function libevdev_enable_event_type(dev::LibEvdevPtr, type::Integer)
	# enables an event type for an input (e.g., EV_REL for relative motion)
	ret = @ccall "libevdev".libevdev_enable_event_type(dev::LibEvdevPtr, Cuint(type))::Cint
    _check_ret(ret, "libevdev_enable_event_type")
    return nothing
end

"""
libevdev_enable_event_code(dev::LibEvdevPtr, type::Integer, code::Integer)

wraps `libevdev_enable_event_code()`.
enables a specific event code (for example `REL_X` to move in X direction) for a given type.
"""
function libevdev_enable_event_code(dev::LibEvdevPtr, type::Integer, code::Integer)
	# enables a specific event code (e.g., REL_X) for a given type
	# last arg is 'data', we don't use it so just pass C_NULL
	ret = @ccall "libevdev".libevdev_enable_event_code(
        dev::LibEvdevPtr,
        Cuint(type),
        Cuint(code),
        C_NULL::Ptr{Cvoid}  # data field here is not used by us, thus ignored
    )::Cint
    _check_ret(ret, "libevdev_enable_event_code")
    return nothing
end

"""
libevdev_uinput_create_from_device(dev::LibEvdevPtr)::LibUinputPtr

wraps `libevdev_uinput_create_from_device()`.
Uses an exisiting input device as a blueprint to create a virtual uinput device.

This wrapper handles the C "out-parameter" and returns the new
`LibUinputPtr` directly.
"""
function libevdev_uinput_create_from_device(dev::LibEvdevPtr)
    # Uses an exisiting input as a blueprint to create a uinput device
    # This wrapper handles the Ref{} stuff internally and just returns the pointer
    uidev_ref = Ref{LibUinputPtr}() # This is the "out parameter"
	ret = @ccall "libevdev".libevdev_uinput_create_from_device(
        dev::LibEvdevPtr,
        LIBEVDEV_UINPUT_OPEN_MANAGED, # this is the -2 value
        uidev_ref::Ref{LibUinputPtr}  # using ref here as referencing stuff in Julia instead of C
    )::Cint

    _check_ret(ret, "libevdev_uinput_create_from_device")
	return uidev_ref[] # Return the actual pointer
end

"""
libevdev_uinput_write_event(uidev::LibUinputPtr, type::Integer, code::Integer, value::Integer)

wraps `libevdev_uinput_write_event()`.
performs an operation for a device (for example move 10 pixels instruction from a mouse-like input to the right).
must be called synced later on
"""
function libevdev_uinput_write_event(uidev::LibUinputPtr, type::Integer, code::Integer, value::Integer)
	# performs an operation onto an event for a device (so like moving the mouse)
	ret = @ccall "libevdev".libevdev_uinput_write_event(
        uidev::LibUinputPtr,
        Cuint(type),
        Cuint(code),
        Cint(value)
    )::Cint
    _check_ret(ret, "libevdev_uinput_write_event")
    return nothing
end

"""
libevdev_free(dev::LibEvdevPtr)

wraps `libevdev_free()`.
frees the memory for a `libevdev` device.
"""
function libevdev_free(dev::LibEvdevPtr)
	# frees off memory for a input device "thing"
    # This is the corrected call (original had libevdev_set_name)
	@ccall "libevdev".libevdev_free(dev::LibEvdevPtr)::Cvoid
end

"""
libevdev_uinput_destroy(uidev::LibUinputPtr)

wraps `libevdev_uinput_destroy()`.
destroys and frees a `libevdev_uinput` device.
"""
function libevdev_uinput_destroy(uidev::LibUinputPtr)
	# destroys an uinput device "thing"
	@ccall "libevdev".libevdev_uinput_destroy(uidev::LibUinputPtr)::Cvoid
end

end # module Libevdev