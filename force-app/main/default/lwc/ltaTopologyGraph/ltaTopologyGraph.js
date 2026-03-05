import { LightningElement, api } from 'lwc';

export default class LtaTopologyGraph extends LightningElement {
  @api topology;

  get hasTopo() {
    return this.topology && this.topology.nodes && this.topology.nodes.length > 0;
  }

  get layout() {
    const topo = this.topology || { nodes: [], edges: [] };
    const jobs = topo.nodes.filter((n) => n.type === 'job');
    const recs = topo.nodes.filter((n) => n.type === 'record');

    const leftX = 20;
    const rightX = 360;
    const nodeW = 300;
    const nodeH = 34;
    const gapY = 10;

    const jobPos = new Map();
    const recPos = new Map();

    jobs.slice(0, 18).forEach((n, idx) => jobPos.set(n.id, { x: leftX, y: 20 + idx * (nodeH + gapY) }));
    recs.slice(0, 18).forEach((n, idx) => recPos.set(n.id, { x: rightX, y: 20 + idx * (nodeH + gapY) }));

    const allPos = (id) => jobPos.get(id) || recPos.get(id);

    const nodes = [];
    jobs.slice(0, 18).forEach((n) => {
      const p = jobPos.get(n.id);
      nodes.push({ id: n.id, label: n.label, w: nodeW, h: nodeH, transform: `translate(${p.x}, ${p.y})`, rectClass: 'node jobNode' });
    });
    recs.slice(0, 18).forEach((n) => {
      const p = recPos.get(n.id);
      nodes.push({ id: n.id, label: n.label, w: nodeW, h: nodeH, transform: `translate(${p.x}, ${p.y})`, rectClass: 'node recordNode' });
    });

    const lines = [];
    (topo.edges || []).forEach((e) => {
      const p1 = allPos(e.fromId);
      const p2 = allPos(e.toId);
      if (!p1 || !p2) return;

      const y1 = p1.y + nodeH / 2;
      const y2 = p2.y + nodeH / 2;

      lines.push({
        key: `${e.fromId}-${e.toId}-${e.type}`,
        x1: jobPos.has(e.fromId) ? p1.x + nodeW : p1.x + nodeW,
        y1,
        x2: jobPos.has(e.toId) ? p2.x : p2.x,
        y2,
        className: e.type === 'spawns' ? 'edge lineageEdge' : 'edge lockEdge',
        marker: e.type === 'spawns' ? 'url(#arrow)' : null
      });
    });

    const height = Math.max(jobs.length, recs.length, 1);
    const viewH = 40 + Math.min(18, height) * (nodeH + gapY);
    return { nodes, lines, viewBox: `0 0 700 ${viewH}` };
  }

  get nodes() { return this.layout.nodes; }
  get lines() { return this.layout.lines; }
  get viewBox() { return this.layout.viewBox; }
}
