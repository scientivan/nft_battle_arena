module hero_adventure::hero_adventure_commented {
    use sui::object::{Self, UID};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;
    use std::string::{String};
    use sui::dynamic_object_field;

    public struct Hero has key, store {
        id: UID,
        name: String,
        level: u64
    }

    public struct Accessory has key, store {
        id: UID,
        name: String,
        category: String,
        bonus_power: u64
    }

    public fun mint_hero(name: String, ctx: &mut TxContext) {
        let hero = Hero {
            id: object::new(ctx),
            name,
            level: 1
        };
        transfer::transfer(hero, tx_context::sender(ctx));
    }

    public fun mint_accessory(name: String, category: String, bonus_power: u64, ctx: &mut TxContext) {
        let accessory = Accessory {
            id: object::new(ctx),
            name,
            category,
            bonus_power
        };
        transfer::transfer(accessory, tx_context::sender(ctx));
    }

    entry fun equip_accessory(hero: &mut Hero, item: Accessory) {
        let category = item.category;
        dynamic_object_field::add(&mut hero.id, category, item);
    }

    const EAccessoryNotFound: u64 = 1;

    entry fun unequip_accessory(hero: &mut Hero, category: String, ctx: &TxContext) {
        assert!(dynamic_object_field::exists_(&hero.id, category), EAccessoryNotFound);
        
        let accessory = dynamic_object_field::remove<String, Accessory>(&mut hero.id, category);
        transfer::public_transfer(accessory, tx_context::sender(ctx));
    }

    public fun has_accessory(hero: &Hero, category: String): bool {
        dynamic_object_field::exists_(&hero.id, category)
    }
}
