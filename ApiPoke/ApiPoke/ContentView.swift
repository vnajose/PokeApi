import SwiftUI

// MARK: - Pokemon Model
struct Pokemon: Codable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let sprites: Sprites
    let types: [TypeSlot]
    
    struct Sprites: Codable {
        let front_default: String?
    }
    
    struct TypeSlot: Codable {
        let type: TypeInfo
    }
    
    struct TypeInfo: Codable {
        let name: String
    }
}

// MARK: - ContentView (Tudo aqui)
struct ContentView: View {
    @State private var pokemon: Pokemon?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""
    
    private let apiURL = "https://pokeapi.co/api/v2/pokemon"
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // MARK: - Search Bar
                    HStack {
                        TextField("Nome ou ID do Pokémon", text: $searchText)
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                        
                        Button(action: searchPokemon) {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                Text("Buscar")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                        .disabled(isLoading)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(radius: 2)
                    
                    // MARK: - Loading State
                    if isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.2)
                            Text("Procurando Pokémon...")
                                .foregroundColor(.gray)
                        }
                        .frame(maxHeight: .infinity)
                    }
                    // MARK: - Error State
                    else if let errorMessage = errorMessage {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.circle.fill")
                                .font(.system(size: 48))
                                .foregroundColor(.red)
                            Text(errorMessage)
                                .font(.headline)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxHeight: .infinity)
                        .padding(20)
                    }
                    // MARK: - Result State
                    else if let pokemon = pokemon {
                        ScrollView {
                            VStack(spacing: 20) {
                                // Image
                                if let imageURL = pokemon.sprites.front_default,
                                   let url = URL(string: imageURL) {
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .empty:
                                            ProgressView()
                                                .frame(height: 200)
                                        case .success(let image):
                                            image
                                                .resizable()
                                                .scaledToFit()
                                                .frame(height: 200)
                                        case .failure:
                                            Image(systemName: "questionmark.circle")
                                                .font(.system(size: 64))
                                                .foregroundColor(.gray)
                                                .frame(height: 200)
                                        @unknown default:
                                            EmptyView()
                                        }
                                    }
                                }
                                
                                // Name and ID
                                VStack(spacing: 8) {
                                    Text(pokemon.name.capitalized)
                                        .font(.title)
                                        .fontWeight(.bold)
                                    Text("ID: #\(pokemon.id)")
                                        .font(.headline)
                                        .foregroundColor(.gray)
                                }
                                
                                // Types
                                HStack {
                                    ForEach(pokemon.types, id: \.type.name) { typeSlot in
                                        Text(typeSlot.type.name.capitalized)
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.blue.opacity(0.2))
                                            .foregroundColor(.blue)
                                            .cornerRadius(16)
                                    }
                                }
                                
                                // Stats
                                VStack(spacing: 16) {
                                    HStack {
                                        Image(systemName: "arrow.up.and.down")
                                            .foregroundColor(.blue)
                                            .frame(width: 24)
                                        
                                        Text("Altura")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        
                                        Spacer()
                                        
                                        Text(String(format: "%.1f m", Double(pokemon.height) / 10.0))
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                    }
                                    
                                    Divider()
                                    
                                    HStack {
                                        Image(systemName: "scalemass")
                                            .foregroundColor(.blue)
                                            .frame(width: 24)
                                        
                                        Text("Peso")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        
                                        Spacer()
                                        
                                        Text(String(format: "%.1f kg", Double(pokemon.weight) / 10.0))
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                    }
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                                .shadow(radius: 2)
                                
                                Spacer()
                            }
                            .padding()
                        }
                    }
                    // MARK: - Initial State
                    else {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 48))
                                .foregroundColor(.gray)
                            Text("Busque um Pokémon para começar")
                                .font(.headline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxHeight: .infinity)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Pokédex")
        }
    }
    
    // MARK: - Search Function
    private func searchPokemon() {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Digite um nome ou ID do Pokémon"
            return
        }
        
        isLoading = true
        errorMessage = nil
        pokemon = nil
        
        let searchQuery = searchText.lowercased().trimmingCharacters(in: .whitespaces)
        let urlString = "\(apiURL)/\(searchQuery)"
        
        guard let url = URL(string: urlString) else {
            errorMessage = "URL inválida"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    errorMessage = "Erro de conexão: \(error.localizedDescription)"
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    errorMessage = "Resposta inválida do servidor"
                    return
                }
                
                if httpResponse.statusCode == 404 {
                    errorMessage = "Pokémon não encontrado. Tente outro nome ou ID."
                    return
                }
                
                guard httpResponse.statusCode == 200 else {
                    errorMessage = "Erro do servidor: \(httpResponse.statusCode)"
                    return
                }
                
                guard let data = data else {
                    errorMessage = "Nenhum dado recebido"
                    return
                }
                
                do {
                    let decoder = JSONDecoder()
                    let decodedPokemon = try decoder.decode(Pokemon.self, from: data)
                    self.pokemon = decodedPokemon
                } catch {
                    errorMessage = "Erro ao processar dados: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
}

