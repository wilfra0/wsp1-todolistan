require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/todos' do        
        @todos = db.execute("SELECT * FROM todos")
        ap @todos
        erb(:'todos/index')
    end

    get '/todos/new' do
        erb(:'todos/new')
    end

    get '/todos/:id/edit' do | id |
      @todo = db.execute('SELECT * FROM todos WHERE id=?' ,id).first
      ap id
      erb (:"todos/edit")
    end

    post '/todos' do
        ap params
        name = params[:name]
        description = params[:description]
        db.execute("INSERT INTO todos (name, description) VALUES (?, ?)", [name, description])
        redirect '/todos'
    end

    get '/todos/:id' do
        id = params[:id]
        @todo = db.execute("SELECT * FROM todos WHERE id = ?", id).first
        ap @todo
        erb(:'todos/show')
    end

    post '/todos/:id/delete' do
        id = params[:id]
        db.execute("DELETE FROM todos where id = ?", [id])
        redirect '/todos'
    end

    post "/todos/:id/update" do | id |
        id = params[:id]
        name = params[:name]
        description = params[:description]
        db.execute("UPDATE todos SET name = ?, description = ? WHERE id = ?", [name, description, id])
        redirect '/todos'
    end

end
