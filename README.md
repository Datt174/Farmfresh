# FarmFresh

FarmFresh is a web app where farmers can sell their products directly to buyers. Buyers can add items to a cart, place orders and track them. Farmers manage their own products, and an admin manages users, orders and reports.

It is built with Java (Servlets and JSP), MySQL, Bootstrap and Apache Tomcat.

# How to run

First, create a MySQL database called farmfresh_db with the tables users, products, cart, cart_items, orders and order_items. Then run setup_tracking.sql to add the order tracking table.

Set your database password in the DB_PASS environment variable. The username is root unless you set DB_USER.

Finally, deploy the project on Tomcat 10 or later and open http://localhost:8080/FarmMarket.

To make an admin, register a normal account and change its role to admin in the users table.
