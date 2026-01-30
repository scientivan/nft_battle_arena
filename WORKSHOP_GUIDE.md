# Hero Adventure Module - Workshop Guide

## Overview

This Sui Move module demonstrates parent-child object relationships using Dynamic Object Fields, a key feature for building composable NFT systems on Sui.

## Key Concepts

### 1. Structs

**Hero Struct**

- Has `key` and `store` abilities
- Fields: `id: UID`, `name: String`, `level: u64`
- Represents the main character that can own accessories

**Accessory Struct**

- Has `key` and `store` abilities
- Fields: `id: UID`, `name: String`, `category: String`, `bonus_power: u64`
- Represents items that can be equipped to a hero

### 2. Dynamic Object Fields vs Vectors

**Why use Dynamic Object Fields instead of a Vector?**

When we equip an accessory to a hero, we use `dynamic_object_field::add()` instead of storing accessories in a `vector<Accessory>`.

**Key Differences:**

1. **Ownership Model**
   - Dynamic Object Fields: The Hero becomes the parent owner of the Accessory object
   - Vector: Would store the entire Accessory data inline, which is not possible with objects that have `key` ability

2. **Object Independence**
   - Dynamic Object Fields: The Accessory maintains its own `UID` and can be removed as a complete object
   - Vector: Cannot store objects with `key` ability (only primitives or `store`-only types)

3. **Flexibility**
   - Dynamic Object Fields: Can add/remove child objects dynamically without recreating the parent
   - Vector: Would require complex serialization/deserialization

4. **Gas Efficiency**
   - Dynamic Object Fields: Only the reference is stored, child objects exist independently
   - Vector: Would need to load entire collection for any access

## Functions Explained

### mint_hero

Creates a new Hero and transfers it to the caller.

### mint_accessory

Creates a new Accessory and transfers it to the caller.

### equip_accessory (entry function)

- Takes a mutable reference to Hero and ownership of Accessory
- Uses `dynamic_object_field::add()` to attach the accessory to the hero's UID
- The category (e.g., "Weapon", "Shield") is used as the key
- Once equipped, the Accessory is owned by the Hero, not the user's address

### unequip_accessory (entry function)

- Takes a mutable reference to Hero and the category name
- First checks if the accessory exists using `assert!`
- Uses `dynamic_object_field::remove()` to detach the accessory
- Transfers the accessory back to the transaction sender
- Error handling: Aborts with `EAccessoryNotFound` if no accessory exists for that category

### has_accessory (helper function)

- Public function to check if a hero has an accessory equipped
- Returns true/false
- Useful for testing and frontend queries

## Test Walkthrough

The test simulates a complete user journey:

1. **Setup**: Create a test user address
2. **Mint Hero**: User creates a hero named "Brave Knight"
3. **Mint Accessory**: User creates a weapon named "Excalibur" with 100 bonus power
4. **Equip**: User equips the weapon to the hero
   - Verify the weapon is attached using `has_accessory()`
5. **Unequip**: User removes the weapon from the hero
   - Verify the weapon is no longer attached
6. **Verify**: Confirm the weapon is back in the user's inventory

## Live Coding Tips for Instructors

1. Start by explaining the structs and why `key` and `store` abilities matter
2. Show how `mint_hero` and `mint_accessory` work first
3. Explain the parent-child relationship concept before coding `equip_accessory`
4. Demonstrate the dynamic object field add/remove operations
5. Run the test step-by-step, explaining each transaction
6. Show how the ownership changes using `sui client objects` (if deploying to testnet)

## Common Student Questions

**Q: Why can't we just use a vector?**
A: Objects with `key` ability represent unique, ownable assets. They need their own UID and can't be stored in vectors.

**Q: What happens if we try to equip two weapons?**
A: The second equip will abort because the key "Weapon" already exists. You'd need different categories or use a different key structure.

**Q: Can we read the accessory data while it's equipped?**
A: Yes, using `dynamic_object_field::borrow()` or `borrow_mut()` to access the child object.

## Next Steps for Students

1. Add a function to get accessory details while equipped
2. Add multiple accessory slots (Weapon, Shield, Armor, etc.)
3. Implement stat bonuses that affect the hero's level or power
4. Create a battle system that uses equipped accessories
