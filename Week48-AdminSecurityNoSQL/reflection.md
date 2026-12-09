# TrailShop — Final Reflection

## The most challenging part

The hardest part was not writing SQL ,but deciding what should happen then data is deleted. Every foreign key forced me to think about real business situation. If product is removed what happens to old orders? If customer leaves can we still keep he's payments? In the end i used RESTRICT for everything that is business or financial record (orders, order_items, payments) and CASCADE for things that only make sense together with parent (order lines, category links, wishlists). Also getting the script in the right dependency order so it rebuilds database from zero and can be runned twice took more tries than i expected.

## What I would change in a redesign

I would use GENERATED ALWAYS AS IDENTITY instead of SERIAL everywhere, like i already tried in Week 39, because it is more modern standart and protects keys from manual inserts. I would also move addresses to separate table. Right now customer has only one address and order stores shipping address as one text field, so it is hard to search by city or to save several addresses. And i would add more strict rules for payments, for example check that payments never go over the order total.

## Difference from my Week 38 version

In Week 38 i started with conceptual model where product belonged only to one category. That design could not handle product like hydration pack, which is backpack and accessory at the same time, so it became product_categories junction table. Final schema also has proper data types, CHECK constraints for prices, stock and statuses, separate payments table so one order can have several payment attempts, indexes on foreign keys, two roles and views. Most of changes came from real queries. Then query was awkward to write usually the problem was in design.

## The new tables

I added wishlists and wishlist_items. Existing tables only saves what customers actually bought, so all information what they want but not ordered yet was lost. One customer can have several named lists, one list has many products and one product can be in many lists. That is many to many relationship, so it needs header table and junction table. If i would put product ids into one column it would break first normal form and questions like "which products are wanted but out of stock" would be very hard to answer.

## What I did not expect

I did not expect that so much of database design is about rules and people and not only about storing data. Constraints, roles and transactions protects data from mistakes made by applications and users, not only from attackers. I was also surprised that PostgreSQL does not index foreign keys automatically and that on small dataset planner just ignores indexes, so performance can be judged only with realistic data size.
