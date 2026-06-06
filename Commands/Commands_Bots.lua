-------------------------------------------------------------------------------------------------------------
--
-- GMAdmin
-- Fork of TrinityAdmin / MangAdmin. See CREDITS.md.
--
-- Copyright (C) 2018 Free Software Foundation, Inc.
-- License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>
-- This is free software: you are free to change and redistribute it.
-- There is NO WARRANTY, to the extent permitted by law.
--
-- You should have received a copy of the GNU General Public License
-- along with this program; if not, write to the Free Software
-- Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
--
-------------------------------------------------------------------------------------------------------------

GMCommands = GMCommands or {}

function GMCommands.BotsAggressiveOn()
  MangAdmin:ChatMsg(".bots aggressive 1")
  MangAdmin:LogAction("Enabled aggressive mode for bots.")
end

function GMCommands.BotsAggressiveOff()
  MangAdmin:ChatMsg(".bots aggressive 0")
  MangAdmin:LogAction("Disabled aggressive mode for bots.")
end

function GMCommands.BotsFollowOn()
  MangAdmin:ChatMsg(".bots follow 1")
  MangAdmin:LogAction("Enabled bot follow mode.")
end

function GMCommands.BotsFollowOff()
  MangAdmin:ChatMsg(".bots follow 0")
  MangAdmin:LogAction("Disabled bot follow mode.")
end

function GMCommands.BotsAttack()
  MangAdmin:ChatMsg(".bots attack")
  MangAdmin:LogAction("Commanded bots to attack current target.")
end

function GMCommands.BotsSetRole(role)
  if role == "" then
    MangAdmin:Print("Please enter a role: 1=Heal, 2=DPS, 3=Tank")
    return
  end
  MangAdmin:ChatMsg(".bots role "..role)
  MangAdmin:LogAction("Set bot role to "..role..".")
end

function GMCommands.BotsAddToGroup(role, amount)
  if role == "" or amount == "" then
    MangAdmin:Print("Please enter both a role (1=Heal, 2=DPS, 3=Tank) and an amount.")
    return
  end
  MangAdmin:ChatMsg(".bots addRoleBotsToGroup "..role.." "..amount)
  MangAdmin:LogAction("Added "..amount.." bots of role "..role.." to group.")
end

function GMCommands.BotAdd(role, amount)
  if role == "" or amount == "" then
    MangAdmin:Print("Please enter both a role (1=Heal, 2=DPS, 3=Tank) and an amount.")
    return
  end
  MangAdmin:ChatMsg(".bot add "..role.." "..amount)
  MangAdmin:LogAction("Added "..amount.." bot(s) of role "..role..".")
end

-- Global aliases for backwards compatibility with FunctionInit.lua
BotsAggressiveOn = GMCommands.BotsAggressiveOn
BotsAggressiveOff = GMCommands.BotsAggressiveOff
BotsFollowOn = GMCommands.BotsFollowOn
BotsFollowOff = GMCommands.BotsFollowOff
BotsAttack = GMCommands.BotsAttack
BotsSetRole = GMCommands.BotsSetRole
BotsAddToGroup = GMCommands.BotsAddToGroup
BotAdd = GMCommands.BotAdd
