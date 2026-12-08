################################################################################
# 
# Updates to old item handlers (overworld use).
# 
################################################################################


#===============================================================================
# Awakening, Chesto Berry, Blue Flute
#===============================================================================
# Adds Drowsiness as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::UseOnPokemon.add(:AWAKENING, proc { |item, qty, pkmn, scene|
  if pkmn.fainted? || ![:SLEEP, :DROWSY].include?(pkmn.status)
    scene.pbDisplay(_INTL("Ça n'aura aucun effet."))
    next false
  end
  case pkmn.status
  when :SLEEP  then msg = _INTL("{1} se réveille.", pkmn.name)
  when :DROWSY then msg = _INTL("{1} became alert again.", pkmn.name)
  end
  pkmn.heal_status
  scene.pbRefresh
  scene.pbDisplay(msg)
  next true
})

ItemHandlers::UseOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE, :POKEFLUTE)

#===============================================================================
# Ice Heal, Aspear Berry
#===============================================================================
# Adds Frostbite as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::UseOnPokemon.add(:ICEHEAL, proc { |item, qty, pkmn, scene|
  if pkmn.fainted? || ![:FROZEN, :FROSTBITE].include?(pkmn.status)
    scene.pbDisplay(_INTL("Ça n'aura aucun effet."))
    next false
  end
  case pkmn.status
  when :FROZEN    then msg = _INTL("{1} est dégelé.", pkmn.name)
  when :FROSTBITE then msg = _INTL("{1}'s frostbite was healed.", pkmn.name)
  end
  pkmn.heal_status
  scene.pbRefresh
  scene.pbDisplay(msg)
  next true
})

ItemHandlers::UseOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)

#===============================================================================
# Gracidea
#===============================================================================
# Can now toggle between Shaymin forms, and fails if the user is Frostbitten.
#-------------------------------------------------------------------------------
ItemHandlers::UseOnPokemon.add(:GRACIDEA, proc { |item, qty, pkmn, scene|
  if !pkmn.isSpecies?(:SHAYMIN) || [:FROZEN, :FROSTBITE].include?(pkmn.status) || PBDayNight.isNight?
    scene.pbDisplay(_INTL("It had no effect."))
    next false
  elsif pkmn.fainted?
    scene.pbDisplay(_INTL("This can't be used on the fainted Pokémon."))
    next false
  end
  form = (pkmn.form == 0) ? 1 : 0
  pkmn.setForm(form) do
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} changed Forme!", pkmn.name))
  end
  next true
})

#===============================================================================
# Reveal Glass
#===============================================================================
# Adds compatibility with any species with the "ForcesOfNature" flag.
#-------------------------------------------------------------------------------
ItemHandlers::UseOnPokemon.add(:REVEALGLASS, proc { |item, qty, pkmn, scene|
  if !pkmn.species_data.has_flag?("ForcesOfNature")
    scene.pbDisplay(_INTL("Ça n'a aucun effet."))
    next false
  elsif pkmn.fainted?
    scene.pbDisplay(_INTL("Cet objet ne fonctionnera pas sur un Pokémon K.O."))
    next false
  end
  newForm = (pkmn.form == 0) ? 1 : 0
  pkmn.setForm(newForm) {
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} change de forme !", pkmn.name))
  }
  next true
})

#===============================================================================
# Ability Patch
#===============================================================================
# Adds the ability to switch from a Hidden Ability.
#-------------------------------------------------------------------------------
ItemHandlers::UseOnPokemon.add(:ABILITYPATCH, proc { |item, qty, pkmn, scene|
  current_abi = pkmn.ability_index
  abils = pkmn.getAbilityList
  new_ability_id = nil

  abils.each do |a|
    new_ability_id = a[0] if (current_abi < 2 && a[1] == 2) || (current_abi == 2 && a[1] == 0)
  end

  if !new_ability_id || pkmn.isSpecies?(:ZYGARDE)
    scene.pbDisplay(_INTL("Ça n'aura aucun effet."))
    next false
  end

  new_ability_name = GameData::Ability.get(new_ability_id).name

  if scene.pbConfirm(_INTL("Changer le talent de {1} ? Il deviendra {2}.", pkmn.name, new_ability_name))
    pkmn.ability_index = current_abi < 2 ? 2 : 0
    pkmn.ability = nil
    scene.pbRefresh
    scene.pbDisplay(_INTL("Le talent de {1} a changé ! C'est désormais {2} !", pkmn.name, new_ability_name))
    next true
  end

  next false
})



################################################################################
# 
# Updates to old battle item handlers (used from the bag).
# 
################################################################################


#===============================================================================
# Awakening, Chesto Berry, Blue Flute
#===============================================================================
# Adds Drowsiness as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:AWAKENING, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  next pbBattleItemCanCureStatus?(:SLEEP, pokemon, scene, showMessages) ||
       pbBattleItemCanCureStatus?(:DROWSY, pokemon, scene, showMessages)
})

ItemHandlers::CanUseInBattle.copy(:AWAKENING, :CHESTOBERRY)

ItemHandlers::CanUseInBattle.add(:BLUEFLUTE, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  if battler&.hasActiveAbility?(:SOUNDPROOF)
    scene.pbDisplay(_INTL("Ça n'aura aucun effet.")) if showMessages
    next false
  end
  next pbBattleItemCanCureStatus?(:SLEEP, pokemon, scene, showMessages) ||
       pbBattleItemCanCureStatus?(:DROWSY, pokemon, scene, showMessages)
})

ItemHandlers::BattleUseOnPokemon.add(:AWAKENING, proc { |item, pokemon, battler, choices, scene|
  oldStatus = pokemon.status
  pokemon.heal_status
  battler&.pbCureStatus(false)
  name = (battler) ? battler.pbThis : pokemon.name
  scene.pbRefresh
  case oldStatus
  when :SLEEP  then scene.pbDisplay(_INTL("{1} se réveille.", name))
  when :DROWSY then scene.pbDisplay(_INTL("{1} became alert again.", name))
  end
})

ItemHandlers::BattleUseOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE)

#===============================================================================
# Poke Flute
#===============================================================================
# Adds Drowsiness as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:POKEFLUTE, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  if battle.allBattlers.none? { |b| [:SLEEP, :DROWSY].include?(b.status) && !b.hasActiveAbility?(:SOUNDPROOF) }
    scene.pbDisplay(_INTL("Ça n'aura aucun effet.")) if showMessages
    next false
  end
  next true
})

ItemHandlers::UseInBattle.add(:POKEFLUTE, proc { |item, battler, battle|
  battle.allBattlers.each do |b|
    b.pbCureStatus(false) if [:SLEEP, :DROWSY].include?(b.status) && !b.hasActiveAbility?(:SOUNDPROOF)
  end
  battle.pbDisplay(_INTL("Tous les Pokémons sont réveillés par la mélodie !"))
})

#===============================================================================
# Ice Heal, Aspear Berry
#===============================================================================
# Adds Frostbite as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:ICEHEAL, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  next pbBattleItemCanCureStatus?(:FROZEN, pokemon, scene, showMessages) ||
       pbBattleItemCanCureStatus?(:FROSTBITE, pokemon, scene, showMessages)
})

ItemHandlers::CanUseInBattle.copy(:ICEHEAL, :ASPEARBERRY)

ItemHandlers::BattleUseOnPokemon.add(:ICEHEAL, proc { |item, pokemon, battler, choices, scene|
  oldStatus = pokemon.status
  pokemon.heal_status
  battler&.pbCureStatus(false)
  name = (battler) ? battler.pbThis : pokemon.name
  scene.pbRefresh
  case oldStatus
  when :FROZEN    then scene.pbDisplay(_INTL("{1} est dégelé.", name))
  when :FROSTBITE then scene.pbDisplay(_INTL("{1}'s frostbite was healed.", name))
  end
})

ItemHandlers::BattleUseOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)


################################################################################
# 
# Updates to old battle item handlers (held items).
# 
################################################################################


#===============================================================================
# Lum Berry
#===============================================================================
# Adds Drowsy/Frostbite as statuses that may be healed.
#-------------------------------------------------------------------------------
Battle::ItemEffects::StatusCure.add(:LUMBERRY,
  proc { |item, battler, battle, forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status == :NONE &&
                  battler.effects[PBEffects::Confusion] == 0
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry", battler) if !forced
    oldStatus = battler.status
    oldConfusion = (battler.effects[PBEffects::Confusion] > 0)
    battler.pbCureStatus(forced)
    battler.pbCureConfusion
    if forced
      battle.pbDisplay(_INTL("{1} sort de sa confusion.", battler.pbThis)) if oldConfusion
    else
      case oldStatus
      when :SLEEP
        battle.pbDisplay(_INTL("{1} se réveille grâce à sa {2} !", battler.pbThis, itemName))
      when :POISON
        battle.pbDisplay(_INTL("{1} guérit du poison grâce à sa {2} !", battler.pbThis, itemName))
      when :BURN
        battle.pbDisplay(_INTL("{1} guérit de sa brûlure grâce à sa {2} !", battler.pbThis, itemName))
      when :PARALYSIS
        battle.pbDisplay(_INTL("{1} guérit de sa paralysie grâce à sa {2} !", battler.pbThis, itemName))
      when :FROZEN
        battle.pbDisplay(_INTL("{1} est dégelé grâce à sa {2} !", battler.pbThis, itemName))
      when :DROWSY
        battle.pbDisplay(_INTL("{1}'s {2} made it alert again!", battler.pbThis, itemName))
      when :FROSTBITE
        battle.pbDisplay(_INTL("{1}'s {2} healed its frostbite!", battler.pbThis, itemName))
      end
      if oldConfusion
        battle.pbDisplay(_INTL("{1} sort de sa confusion grâce à sa {2} !", battler.pbThis, itemName))
      end
    end
    next true
  }
)

#===============================================================================
# Chesto Berry
#===============================================================================
# Adds Drowsiness as a status that may be healed.
#-------------------------------------------------------------------------------
Battle::ItemEffects::StatusCure.add(:CHESTOBERRY,
  proc { |item, battler, battle, forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if ![:SLEEP, :DROWSY].include?(battler.status)
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry", battler) if !forced
    case battler.status
    when :SLEEP  then msg = _INTL("{1} se réveille grâce à sa {2} !", battler.pbThis, itemName)
    when :DROWSY then msg = _INTL("{1}'s {2} made it alert again!", battler.pbThis, itemName)
    end
    battler.pbCureStatus(forced)
    battle.pbDisplay(msg) if !forced
    next true
  }
)

#===============================================================================
# Aspear Berry
#===============================================================================
# Adds Frostbite as a status that may be healed.
#-------------------------------------------------------------------------------
Battle::ItemEffects::StatusCure.add(:ASPEARBERRY,
  proc { |item, battler, battle, forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if ![:FROZEN, :FROSTBITE].include?(battler.status)
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry", battler) if !forced
    case battler.status
    when :FROZEN    then msg = _INTL("{1} est degelé grâce à sa {2} !", battler.pbThis, itemName)
    when :FROSTBITE then msg = _INTL("{1}'s {2} healed its frostbite!", battler.pbThis, itemName)
    end
    battler.pbCureStatus(forced)
    battle.pbDisplay(msg) if !forced
    next true
  }
)

#===============================================================================
# Red Card
#===============================================================================
# Adds Guard Dog immunity.
#-------------------------------------------------------------------------------
Battle::ItemEffects::AfterMoveUseFromTarget.add(:REDCARD,
  proc { |item, battler, user, move, switched_battlers, battle|
    next if !switched_battlers.empty? || user.fainted?
    newPkmn = battle.pbGetReplacementPokemonIndex(user.index, true)
    next if newPkmn < 0
    battle.pbCommonAnimation("UseItem", battler)
    battle.pbDisplay(_INTL("{1} held up its {2} against {3}!",
       battler.pbThis, battler.itemName, user.pbThis(true)))
    battler.pbConsumeItem
    next if user.effects[PBEffects::Commander]
    if user.hasActiveAbility?([:SUCTIONCUPS, :GUARDDOG]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(user)
      if Battle::Scene::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} anchors itself!", user.pbThis))
      else
        battle.pbDisplay(_INTL("{1} anchors itself with {2}!", user.pbThis, user.abilityName))
      end
      battle.pbHideAbilitySplash(user)
      next
    end
    if user.effects[PBEffects::Ingrain]
      battle.pbDisplay(_INTL("{1} anchored itself with its roots!", user.pbThis))
      next
    end
    battle.pbRecallAndReplace(user.index, newPkmn, true)
    battle.pbDisplay(_INTL("{1} was dragged out!", user.pbThis))
    battle.pbClearChoice(user.index)
    switched_battlers.push(user.index)
    battle.moldBreaker = false
    battle.pbOnBattlerEnteringBattle(user.index)
  }
)

#===============================================================================
# Quick Claw
#===============================================================================
# Cannot trigger if the user has Mycelium Might and used a status move.
#-------------------------------------------------------------------------------
Battle::ItemEffects::PriorityBracketChange.add(:QUICKCLAW,
  proc { |item, battler, battle|
    if battler.hasActiveAbility?(:MYCELIUMMIGHT)
      pri = Battle::AbilityEffects.triggerPriorityBracketChange(battler.ability, battler, battle)
      next pri if pri != 0
    end
    next 1 if battle.pbRandom(100) < 20
  }
)

#===============================================================================
# Sticky Barb
#===============================================================================
# Records transferred item to new holder's stolen item data.
#-------------------------------------------------------------------------------
Battle::ItemEffects::OnBeingHit.add(:STICKYBARB,
  proc { |item, user, target, move, battle|
    next if !move.pbContactMove?(user) || !user.affectedByContactEffect?
    next if user.fainted? || user.item
    user.setStolenItem(target.item_id, target)
    user.item = target.item
    target.item = nil
    target.effects[PBEffects::Unburden] = true if target.hasActiveAbility?(:UNBURDEN)
    if battle.wildBattle? && !user.opposes? &&
       !user.initialItem && user.item == target.initialItem
      user.setInitialItem(user.item)
      target.setInitialItem(nil)
    end
    battle.pbDisplay(_INTL("{1} transmet ses {2} à {3} !",
       target.pbThis, user.itemName, user.pbThis(true)))
  }
)