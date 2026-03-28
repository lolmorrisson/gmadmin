function BotsAggressiveOn()
  MangAdmin:ChatMsg(".bots aggressive 1")
  MangAdmin:LogAction("Enabled aggressive mode for bots.")
end

function BotsAggressiveOff()
  MangAdmin:ChatMsg(".bots aggressive 0")
  MangAdmin:LogAction("Disabled aggressive mode for bots.")
end

function BotsFollowOn()
  MangAdmin:ChatMsg(".bots follow 1")
  MangAdmin:LogAction("Enabled bot follow mode.")
end

function BotsFollowOff()
  MangAdmin:ChatMsg(".bots follow 0")
  MangAdmin:LogAction("Disabled bot follow mode.")
end

function BotsAttack()
  MangAdmin:ChatMsg(".bots attack")
  MangAdmin:LogAction("Commanded bots to attack current target.")
end

function BotsSetRole(role)
  if role == "" then
    MangAdmin:Print("Please enter a role: 1=Heal, 2=DPS, 3=Tank")
    return
  end
  MangAdmin:ChatMsg(".bots role "..role)
  MangAdmin:LogAction("Set bot role to "..role..".")
end

function BotsAddToGroup(role, amount)
  if role == "" or amount == "" then
    MangAdmin:Print("Please enter both a role (1=Heal, 2=DPS, 3=Tank) and an amount.")
    return
  end
  MangAdmin:ChatMsg(".bots addRoleBotsToGroup "..role.." "..amount)
  MangAdmin:LogAction("Added "..amount.." bots of role "..role.." to group.")
end

function BotAdd(role, amount)
  if role == "" or amount == "" then
    MangAdmin:Print("Please enter both a role (1=Heal, 2=DPS, 3=Tank) and an amount.")
    return
  end
  MangAdmin:ChatMsg(".bot add "..role.." "..amount)
  MangAdmin:LogAction("Added "..amount.." bot(s) of role "..role..".")
end
