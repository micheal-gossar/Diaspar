#ifndef RENDERPIPELINE_H
#define RENDERPIPELINE_H

enum class PipelineType {
	REG,
	PARTICAL,
	NPC,
	DECAL
}

class RenderPipeline {
	RenderPipeline(PipelineType pipelineType);
	~RenderPipeline();
	
}

#endif