import 'package:platform_maps_flutter/platform_maps_flutter.dart';

/// https://www.uprm.edu/p/matricula/abreviaturas_de_los_edificios_rum
class RoomData {
  const RoomData({required this.name, this.location});

  final String name;
  final LatLng? location;
}

// If a room code does not have a location, it's because I forgor or I don't know it!
const Map<String, RoomData> roomCodes = {
  'AE': RoomData(
    name: 'Administración de Empresas',
    location: LatLng(18.2172817, -67.1424168),
  ),
  'AI': RoomData(name: 'Antiguo Instituto'),
  'AM': RoomData(
    name: 'Ingeniería Agrícola',
    location: LatLng(18.2140472, -67.1418556),
  ),
  'AP': RoomData(name: 'Anexo Piñero'),
  'AR': RoomData(
    name: 'Artes Plásticas',
    location: LatLng(18.2182359, -67.1431795),
  ),
  'AZ': RoomData(
    name: 'Finca Alzamora',
    location: LatLng(18.2161113, -67.1464238),
  ),
  'B': RoomData(name: 'Biología', location: LatLng(18.2127011, -67.1384620)),
  'C': RoomData(name: 'Celis', location: LatLng(18.2094154, -67.1409285)),
  'CA': RoomData(name: 'Campo Atlético'),
  'CD': RoomData(
    name: 'Centro de Investigación y Desarrollo (CID)',
    location: LatLng(18.2114135, -67.1369245),
  ),
  'CH': RoomData(name: 'Chardón', location: LatLng(18.2106352, -67.1402402)),
  'CI': RoomData(
    name: 'Ingeniería Civil',
    location: LatLng(18.2148355, -67.1392380),
  ),
  'CM': RoomData(
    name: 'Coliseo Mangual',
    location: LatLng(18.2130325, -67.1439427),
  ),
  'CS': RoomData(name: 'Cancha Softball'),
  'CT': RoomData(
    name: 'Cancha de Tenis',
    location: LatLng(18.216166, -67.1448617),
  ),
  'EA': RoomData(
    name: 'Estudios Aeroespaciales',
    location: LatLng(18.2086949, -67.1401114),
  ),
  'EE': RoomData(
    name: 'Edificio de Enfermería',
    location: LatLng(18.2123903, -67.1418982),
  ),
  'EI': RoomData(name: 'Estación de Isabela'),
  'EL': RoomData(name: 'Estación de Lajas'),
  'EN': RoomData(name: 'Laboratorio de Entomología'),
  'EP': RoomData(name: 'Escuela Pública'),
  'F': RoomData(
    name: 'Física, Geología, Ciencias Marinas',
    location: LatLng(18.2110242, -67.1391462),
  ),
  'FI': RoomData(name: 'Otras Fincas'),
  'GE': RoomData(
    name: 'Gimnasio Ángel F. Espada',
    location: LatLng(18.2120494, -67.1432023),
  ),
  'HO': RoomData(name: 'Hospital', location: LatLng(18.2101599, -67.1426064)),
  'IA': RoomData(name: 'Invernadero de Horticultura'),
  'IB-1': RoomData(
    name: 'Salones de Instrucción Bibliotecaria (Biblioteca General)',
    location: LatLng(18.2112289, -67.1417261),
  ),
  'IB-2': RoomData(
    name: 'Salones de Instrucción Bibliotecaria (Biblioteca General)',
    location: LatLng(18.2112289, -67.1417261),
  ),
  'II': RoomData(
    name: 'Ingeniería Industrial',
    location: LatLng(18.2105104, -67.1396452),
  ),
  'IC': RoomData(name: 'Invernadero de Protección de Cultivos'),
  'IH': RoomData(name: 'Invernadero de Horticultura'),
  'IP': RoomData(name: 'Invernadero de Industria Pecuaria'),
  'IQ': RoomData(
    name: 'Ingeniería Química',
    location: LatLng(18.2147517, -67.1402723),
  ),
  'L': RoomData(
    name: 'Antonio Lucchetti (Ingeniería Mecánica)',
    location: LatLng(18.2086949, -67.1401114),
  ),
  'M': RoomData(
    name: 'Luis Monzón (Matemáticas)',
    location: LatLng(18.2097013, -67.1417944),
  ),
  'MI': RoomData(
    name: 'Miradero (Artes Plásticas)',
    location: LatLng(18.2168371, -67.1409592),
  ),
  'MG': RoomData(name: 'Isla Magueyes'),
  'P': RoomData(
    name: 'Jesús T. Piñero (Agricultura)',
    location: LatLng(18.2103712, -67.1437366),
  ),
  'PA': RoomData(
    name: 'Piscina Alumni',
    location: LatLng(18.2162657, -67.1434588),
  ),
  'PS': RoomData(
    name: 'Pista Sintética',
    location: LatLng(18.214371, -67.1436449),
  ),
  'Q': RoomData(name: 'Química', location: LatLng(18.2126203, -67.1407494)),
  'RA': RoomData(name: 'Alfredo Ramírez de Arellano y Rosell'),
  'S': RoomData(
    name: 'Luis Stefani (Ingeniería)',
    location: LatLng(18.2097509, -67.1393112),
  ),
  'SA': RoomData(
    name: 'Sánchez Hall (ROTC)',
    location: LatLng(18.2091277, -67.1398739),
  ),
  'SH': RoomData(
    name: 'Efraín Sánchez Hidalgo (Economía y PPMES)',
    location: LatLng(18.211705141192773, -67.14033669830644),
  ),
  'OF': RoomData(
    name: 'Oficinas de Facultad',
    location: LatLng(18.2117534, -67.141015),
  ),
  'T': RoomData(
    name: 'Terrats (Pagaduría y Finanzas)',
    location: LatLng(18.2103244, -67.1392446),
  ),
  'TA': RoomData(
    name: 'Taller de Artes Gráficas',
    location: LatLng(18.2133836, -67.1413917),
  ),
};
