module JuAutoGUI

# export stuff
export create_mouse, move_mouse, destroy_uinput

if Sys.iswindows()
	error("Unsupported: Windows is currently unsupported")
elseif Sys.isapple()
	error("Unsupported: MacOS is currently unsupported")
elseif Sys.islinux()
	function __init__()
		@warn "Limited Support: Linux (+GNU) has limited support"
	end
	include("./linux_helper.jl")
	using .LinuxHelper
end

end
