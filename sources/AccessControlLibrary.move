module Madhu_addr::AccessControl {
    use aptos_framework::signer;
    use std::vector;
    
    /// Error codes
    const E_NOT_OWNER: u64 = 1;
    const E_NOT_AUTHORIZED: u64 = 2;
    const E_ALREADY_AUTHORIZED: u64 = 3;
    
    /// Struct representing access control for a resource
    struct AccessControlList has store, key {
        owner: address,                    // Owner of the resource
        authorized_users: vector<address>, // List of authorized users
    }
    
    /// Function to initialize access control for a resource
    public fun initialize_access_control(owner: &signer) {
        let owner_addr = signer::address_of(owner);
        let acl = AccessControlList {
            owner: owner_addr,
            authorized_users: vector::empty<address>(),
        };
        move_to(owner, acl);
    }
    
    /// Function to grant access to a user (only owner can do this)
    public fun grant_access(
        owner: &signer, 
        resource_owner: address, 
        user_to_authorize: address
    ) acquires AccessControlList {
        let owner_addr = signer::address_of(owner);
        let acl = borrow_global_mut<AccessControlList>(resource_owner);
        
        // Only the owner can grant access
        assert!(acl.owner == owner_addr, E_NOT_OWNER);
        
        // Check if user is already authorized
        assert!(!vector::contains(&acl.authorized_users, &user_to_authorize), E_ALREADY_AUTHORIZED);
        
        // Add user to authorized list
        vector::push_back(&mut acl.authorized_users, user_to_authorize);
    }
    
    /// Function to check if a user has access to a resource
    public fun has_access(user: address, resource_owner: address): bool acquires AccessControlList {
        let acl = borrow_global<AccessControlList>(resource_owner);
        
        // Owner always has access
        if (acl.owner == user) {
            return true
        };
        
        // Check if user is in authorized list
        vector::contains(&acl.authorized_users, &user)
    }
}