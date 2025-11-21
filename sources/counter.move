module 0x0::counter {

    // Importuri mai simple, folosind numele modulului ca alias
    use sui::object::{Self, ID, UID}; // Am adăugat ID pentru a defini Evenimentele
    use sui::tx_context::{Self, TxContext, sender};
    use sui::event;
    use sui::transfer;

    // Cod de eroare
    const E_NOT_OWNER: u64 = 1;

    // Eveniment creat pentru Counter
    // Important: Evenimentele trebuie să folosească object::ID, nu object::UID
    public struct CounterCreatedEvent has store, copy, drop {
        id: ID,                 // Tipul trebuie să fie ID
        owner: address,
        timestamp_ms: u64,
    }

    // Eveniment pentru incrementare
    public struct CounterIncrementedEvent has store, copy, drop {
        id: ID,                 // Tipul trebuie să fie ID
        new_value: u64,
    }

    // Obiect Counter (Obiectul SUI)
    public struct Counter has key, store {
        id: UID, 
        value: u64,
        owner: address,
        created_at: u64, 
    }

    // Functie pentru creare Counter
    public fun create_counter(ctx: &mut TxContext) {
        let sender_addr = tx_context::sender(ctx);
        let now = 0; 
        
        let counter_obj = Counter {
            id: object::new(ctx), // Creează un nou UID
            owner: sender_addr,
            value: 0,
            created_at: now,
        };

        // Emit evenimentul de creare
        event::emit(CounterCreatedEvent {
            id: object::id(&counter_obj), // Folosește object::id() pentru a extrage un ID
            owner: sender_addr,
            timestamp_ms: now,
        });

        // Trimitem obiectul Counter noului său proprietar (sender-ul tranzacției)
        transfer::public_transfer(counter_obj, sender_addr); // Recomandat: public_transfer
    }

    // Functie pentru incrementare
    public fun increment(counter: &mut Counter, ctx: &TxContext) {
        let caller = tx_context::sender(ctx); 

        if (caller != counter.owner) {
            // Dacă condiția e adevărată, se oprește execuția cu codul de eroare
            abort E_NOT_OWNER; 
        }; 
        
        counter.value = counter.value + 1;

        // Emit evenimentul de incrementare
        event::emit(CounterIncrementedEvent {
            id: object::id(counter), // Folosește object::id() pentru ID
            new_value: counter.value,
        });
    }
}