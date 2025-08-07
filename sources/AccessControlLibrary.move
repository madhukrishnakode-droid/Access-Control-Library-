module Madhu_addr::AccessControl {module Madhu_addr::AccessControl {
    use aptos_framework::signer;
    use std::vector;
    const E_NOT_OWNER: u64 = 1;
    const E_NOT_AUTHORIZED: u64 = 2;
    const E_ALREADY_AUTHORIZED: u64 = 3;
    struct AccessControlList has store, key {
        owner: address,                   
        authorized_users: vector<address>,
    }
    public fun initialize_access_control(owner: &signer) {
        let owner_addr = signer::address_of(owner);
        let acl = AccessControlList {
            owner: owner_addr,
            authorized_users: vector::empty<address>(),
        };
        move_to(owner, acl);
    }
    public fun grant_access(
        owner: &signer, 
        resource_owner: address, 
        user_to_authorize: address
    ) acquires AccessControlList {
        let owner_addr = signer::address_of(owner);
        let acl = borrow_global_mut<AccessControlList>(resource_owner);
        assert!(acl.owner == owner_addr, E_NOT_OWNER);
        assert!(!vector::contains(&acl.authorized_users, &user_to_authorize), E_ALREADY_AUTHORIZED);
        vector::push_back(&mut acl.authorized_users, user_to_authorize);
    }
    public fun has_access(user: address, resource_owner: address): bool acquires AccessControlList {
        let acl = borrow_global<AccessControlList>(resource_owner);
        if (acl.owner == user) {
            return true
        };
        vector::contains(&acl.authorized_users, &user)
    }
}
}
