
package.path = os.getenv("BizHawk_ULibPath") .. package.path
require "lib"

print("READY" .. (__3DS_MODE and " (3DS MODE)" or ""))

while true do
    lib.main()
    emu.frameadvance()
end
