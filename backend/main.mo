import Principal "mo:base/Principal";
import Array "mo:base/Array";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Bool "mo:base/Bool";

actor RevEraICP {
  // Stable storage for events, users, tickets, and referrals
  stable var events : [Event] = [];
  stable var users : [User] = [];
  stable var tickets : [Ticket] = [];
  stable var referrals : [Referral] = [];
  stable var admin : Principal = Principal.fromText("aaaaa-aa"); // Placeholder admin principal

  // Types
  type Event = {
    id : Nat;
    title : Text;
    description : Text;
    date : Text;
    city : Text;
    category : Text;
    organizer : Principal;
    price : Nat; // Price in ICP (in smallest unit, e.g., 1_000_000 for 1 ICP)
    status : Text; // "pending", "approved", "rejected"
  };

  type User = {
    id : Principal;
    email : ?Text;
    referralLink : Text;
    referredBy : ?Principal;
    balance : Nat; // Balance in ICP
  };

  type Ticket = {
    id : Nat;
    eventId : Nat;
    owner : Principal;
    isUsed : Bool;
  };

  type Referral = {
    referrer : Principal;
    referred : Principal;
    eventId : ?Nat;
    reward : Nat; // Reward in ICP
  };

  // Helper function to generate unique referral link
  private func generateReferralLink(principal : Principal) : Text {
    "https://rev.era-icp.com/ref/" # Principal.toText(principal);
  };

  // Helper function for Array.find
  private func findUser(users : [User], id : Principal) : ?User {
    Array.find<User>(users, func(u : User) : Bool { Principal.equal(u.id, id) });
  };

  private func findEvent(events : [Event], id : Nat) : ?Event {
    Array.find<Event>(events, func(e : Event) : Bool { e.id == id and e.status == "approved" });
  };

  // Helper function to find index in array (custom implementation since Array.findIndex is not available)
  private func findEventIndex(events : [Event], id : Nat) : ?Nat {
    var index : Nat = 0;
    for (e in events.vals()) {
      if (e.id == id) {
        return ?index;
      };
      index += 1;
    };
    null;
  };

  private func findUserIndex(users : [User], id : Principal) : ?Nat {
    var index : Nat = 0;
    for (u in users.vals()) {
      if (Principal.equal(u.id, id)) {
        return ?index;
      };
      index += 1;
    };
    null;
  };

  // Register a new user
  public shared(msg) func registerUser(email : ?Text, referredBy : ?Text) : async Bool {
    let caller = msg.caller;
    let existingUser = findUser(users, caller);
    switch (existingUser) {
      case (?_user) { return false; }; // User already exists
      case null {
        let referralPrincipal = switch (referredBy) {
          case (?link) {
            let principalStr = Text.replace(link, #text("https://rev.era-icp.com/ref/"), "");
            try {
              ?Principal.fromText(principalStr);
            } catch (e) {
              null;
            };
          };
          case null { null };
        };
        let newUser : User = {
          id = caller;
          email = email;
          referralLink = generateReferralLink(caller);
          referredBy = referralPrincipal;
          balance = 0;
        };
        users := Array.append(users, [newUser]);
        switch (referralPrincipal) {
          case (?referrer) {
            // Record referral
            let referral : Referral = {
              referrer = referrer;
              referred = caller;
              eventId = null;
              reward = 0;
            };
            referrals := Array.append(referrals, [referral]);
          };
          case null {};
        };
        return true;
      };
    };
  };

  // Create a new event (pending approval)
  public shared(msg) func createEvent(title : Text, description : Text, date : Text, city : Text, category : Text, price : Nat) : async Nat {
    let eventId = events.size() + 1;
    let newEvent : Event = {
      id = eventId;
      title = title;
      description = description;
      date = date;
      city = city;
      category = category;
      organizer = msg.caller;
      price = price;
      status = "pending";
    };
    events := Array.append(events, [newEvent]);
    eventId;
  };

  // Approve or reject an event (admin only)
  public shared(msg) func manageEvent(eventId : Nat, status : Text) : async Bool {
    if (not Principal.equal(msg.caller, admin)) { return false; };
    let eventIndex = findEventIndex(events, eventId);
    switch (eventIndex) {
      case (?index) {
        let event = events[index];
        let updatedEvents = Array.tabulate<Event>(events.size(), func(i : Nat) : Event {
          if (i == index) { { event with status = status } } else { events[i] }
        });
        events := updatedEvents;
        true;
      };
      case null { false };
    };
  };

  // Purchase a ticket
  public shared(msg) func purchaseTicket(eventId : Nat) : async ?Nat {
    let caller = msg.caller;
    let event = findEvent(events, eventId);
    switch (event) {
      case (?ev) {
        let user = findUser(users, caller);
        switch (user) {
          case (?u) {
            if (u.balance >= ev.price) {
              let ticketId = tickets.size() + 1;
              let newTicket : Ticket = {
                id = ticketId;
                eventId = eventId;
                owner = caller;
                isUsed = false;
              };
              tickets := Array.append(tickets, [newTicket]);
              let updatedUsers = Array.tabulate<User>(users.size(), func(i : Nat) : User {
                let user = users[i];
                if (Principal.equal(user.id, caller)) { { user with balance = user.balance - ev.price } } else { user }
              });
              users := updatedUsers;
              // Reward referrer if exists
              switch (u.referredBy) {
                case (?referrer) {
                  let reward : Nat = if (ev.price >= 100) { (ev.price * 5) / 100 } else { 0 }; // Safe 5% reward
                  let updatedUsersWithReward = Array.tabulate<User>(users.size(), func(i : Nat) : User {
                    let user = users[i];
                    if (Principal.equal(user.id, referrer)) { { user with balance = user.balance + reward } } else { user }
                  });
                  users := updatedUsersWithReward;
                  let referral : Referral = {
                    referrer = referrer;
                    referred = caller;
                    eventId = ?eventId;
                    reward = reward;
                  };
                  referrals := Array.append(referrals, [referral]);
                };
                case null {};
              };
              ?ticketId;
            } else {
              null;
            };
          };
          case null { null };
        };
      };
      case null { null };
    };
  };

  // Get all approved events
  public query func getEvents() : async [Event] {
    Array.filter<Event>(events, func(e : Event) : Bool { e.status == "approved" });
  };

  // Get user tickets
  public query func getUserTickets(caller : Principal) : async [Ticket] {
    Array.filter<Ticket>(tickets, func(t : Ticket) : Bool { Principal.equal(t.owner, caller) });
  };

  // Get user profile
  public query func getUser(caller : Principal) : async ?User {
    findUser(users, caller);
  };

  // Deposit ICP to user balance
  public shared(msg) func depositICP(amount : Nat) : async Bool {
    let caller = msg.caller;
    let userIndex = findUserIndex(users, caller);
    switch (userIndex) {
      case (?index) {
        let user = users[index];
        let updatedUsers = Array.tabulate<User>(users.size(), func(i : Nat) : User {
          if (i == index) { { user with balance = user.balance + amount } } else { users[i] }
        });
        users := updatedUsers;
        true;
      };
      case null { false };
    };
  };
};