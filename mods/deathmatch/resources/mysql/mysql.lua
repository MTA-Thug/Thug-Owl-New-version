--[[
* ***********************************************************************************************************************


* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]
-- Production Server
production = (get( "production_server" ) == "1" or false)
socket = get( "socket" ) or ""

-- connection settings
hostname = get( "hostname" )
username = get( "username" )
password = get( "password" )
database = get( "database" )
port = tonumber( get( "port" ) )

core_hostname = get( "core_hostname" )
core_username = get( "core_username" )
core_password = get( "core_password" )
core_database = get( "core_database" )
core_port = tonumber( get( "core_port" ) )

local dbConns = {}

function createConnection(res, db)
	if ((db and db == "mta_owl") or not db) and not dbConns.mta_owl then
		dbConns.mta_owl = dbConnect("mysql","dbname=".. database ..";host="..hostname..";port="..port..";"..socket, username, password, "autoreconnect=1")
		if dbConns.mta_owl then
			if eventName then
				outputDebugString("[MYSQL] createConnection / "..database.." / CONECTADA LA DB DE MTA")
			else
				connectToDatabase(res) -- Restart the connection for the MySQL Module
				outputDebugString("[MYSQL] reconnectConnection / "..database.." / OK MTA")
			end
		else
			if eventName then
				cancelEvent(true, "Cannot connect to the database.")
				outputDebugString("[MYSQL] createConnection / "..database.." / FAILED MTA")
			else
				outputDebugString("[MYSQL] reconnectConnection / "..database.." / FAILED MTA")
			end
		end
		-- create the migrations table if it didn't already exist.
		createMigrationsTable()
	elseif (db and db == "core") and not dbConns.core then
		dbConns.core = dbConnect("mysql","dbname=".. core_database ..";host="..core_hostname..";port="..core_port..";"..socket, core_username, core_password, "autoreconnect=0")
		if dbConns.core then
			if eventName then
				outputDebugString("[MYSQL] createConnection / "..core_database.." / CONECTADA LA BD DE FORO")
			else
				outputDebugString("[MYSQL] reconnectConnection / "..core_database.." / OK FORO")
			end
		else
			if eventName then
				cancelEvent(true, "Cannot connect to the database.")
				outputDebugString("[MYSQL] createConnection / "..core_database.." / FAILED FORO")
			else
				outputDebugString("[MYSQL] reconnectConnection / "..core_database.." / FAILED FORO")
			end
		end
	end

	if not eventName then
		return dbConns[db]
	end
end
addEventHandler("onResourceStart", resourceRoot, createConnection)

function getConn(db)
	if isElement(dbConns[db or 'mta_owl']) then
		return dbConns[db or 'mta_owl']
	else
		return createConnection(false, db or 'mta_owl')
	end
end

function getSmallestID( table, index )
	index = index or 'id'
	return "(SELECT MIN(e1."..index.."+1) FROM "..table.." AS e1 LEFT JOIN "..table.." AS e2 ON e1."..index.." +1 = e2."..index.." WHERE e2."..index.." IS NULL)"
end
